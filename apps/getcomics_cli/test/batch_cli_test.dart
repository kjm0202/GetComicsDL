import 'dart:async';

import 'package:args/command_runner.dart';
import 'package:getcomics_cli/src/batch_cli_renderer.dart';
import 'package:getcomics_cli/src/commands/batch_command.dart';
import 'package:getcomics_cli/src/commands/download_command.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:test/test.dart';

void main() {
  group('BatchCommand & DownloadCommand --all-pages', () {
    test('parses batch options with defaults and clamps per-page to 1..100', () async {
      BatchCliOptions? captured;
      final runner = CommandRunner<int>('getcomics', 'test')
        ..addCommand(
          BatchCommand(
            execute: (opts) async {
              captured = opts;
              return 0;
            },
          ),
        );

      final code = await runner.run([
        'batch',
        'venom',
        '--per-page',
        '250',
        '--max-pages',
        '5',
        '--max-posts',
        '100',
        '--delay-ms',
        '250',
        '--skip-unsupported',
        '--dry-run',
      ]);

      expect(code, 0);
      expect(captured, isNotNull);
      expect(captured!.config.query, 'venom');
      expect(captured!.config.startPage, 1);
      expect(captured!.config.perPage, 100);
      expect(captured!.config.maxPages, 5);
      expect(captured!.config.maxPosts, 100);
      expect(captured!.config.pageDelay, const Duration(milliseconds: 250));
      expect(captured!.config.skipCompleted, isTrue);
      expect(captured!.config.skipUnsupportedOnly, isTrue);
      expect(captured!.config.dryRun, isTrue);
      expect(
        captured!.config.organizeModeOverride,
        FolderOrganizeMode.byQueryAndPost,
      );
    });

    test('delegates download --all-pages to batch executor', () async {
      BatchCliOptions? captured;
      final runner = CommandRunner<int>('getcomics', 'test')
        ..addCommand(
          DownloadCommand(
            batchExecute: (opts) async {
              captured = opts;
              return 0;
            },
          ),
        );

      final code = await runner.run([
        'download',
        'spider-man',
        '--all-pages',
        '--page',
        '2',
        '--limit',
        '40',
        '--no-skip-completed',
      ]);

      expect(code, 0);
      expect(captured, isNotNull);
      expect(captured!.config.query, 'spider-man');
      expect(captured!.config.startPage, 2);
      expect(captured!.config.perPage, 40);
      expect(captured!.config.skipCompleted, isFalse);
    });
  });

  group('BatchCliDashboard & runBatchDownloadCli', () {
    test('keeps TTY output bounded within 16 lines for 300 tasks and strips ANSI controls', () {
      final buffer = StringBuffer();
      final dashboard = BatchCliDashboard(
        output: buffer,
        tty: true,
        columns: 72,
        maxLines: 16,
      );

      final taskIds = [for (var i = 0; i < 300; i++) 't_$i'];
      final tasks = [
        for (var i = 0; i < 300; i++)
          BatchCliTask(
            id: 't_$i',
            title: i == 0 ? 'Venom\x1b[31m #1 (한글 제목 테스트 아주 긴 문자열)' : 'Venom #$i.cbz',
            status: i < 10
                ? DownloadStatus.downloading
                : (i < 20 ? DownloadStatus.completed : DownloadStatus.queued),
            receivedBytes: 500,
            totalBytes: 1000,
            bytesPerSecond: i < 10 ? 1024 * 1024 : 0,
          ),
      ];

      final progress = BatchDownloadProgress(
        query: 'venom',
        phase: BatchPhase.crawling,
        currentPage: 5,
        pagesFetched: 5,
        totalPages: 20,
        discoveredPosts: 250,
        discoveredFiles: 300,
        enqueuedFiles: 300,
        enqueuedTaskIds: taskIds,
      );

      final counts = dashboard.update(progress, tasks);
      expect(counts.total, 300);
      expect(counts.active, 10);
      expect(counts.completed, 10);
      expect(counts.queued, 280);

      final renderedLines = buffer.toString().split('\r\n');
      // Last split item after trailing \r\n is empty
      expect(renderedLines.length - 1, lessThanOrEqualTo(16));
      // Untrusted ANSI color code from comic title must be sanitized
      expect(buffer.toString(), isNot(contains('\x1b[31m')));
    });

    test('handles SIGINT during drain by stopping crawl, calling pauseAll, and returning 130', () async {
      final interrupts = StreamController<void>();
      final output = StringBuffer();
      var pauseCalls = 0;
      BatchCancelToken? observedToken;

      final exitCodeFuture = runBatchDownloadCli(
        config: const BatchDownloadConfig(query: 'venom'),
        output: output,
        tty: false,
        interrupts: interrupts.stream,
        refreshInterval: const Duration(milliseconds: 20),
        runBatch: (
          config, {
          cancelToken,
          onProgress,
          waitForDownloads = true,
        }) async {
          observedToken = cancelToken;
          final p = BatchDownloadProgress(
            query: config.query,
            phase: BatchPhase.completed,
            currentPage: 1,
            pagesFetched: 1,
            totalPages: 1,
            discoveredPosts: 1,
            discoveredFiles: 1,
            enqueuedFiles: 1,
            enqueuedTaskIds: const ['t1'],
          );
          onProgress?.call(p);
          return p;
        },
        taskSnapshot: () => const [
          BatchCliTask(
            id: 't1',
            title: 'Venom #1.cbz',
            status: DownloadStatus.downloading,
            receivedBytes: 100,
            totalBytes: 1000,
            bytesPerSecond: 1000,
          ),
        ],
        pauseAll: () {
          pauseCalls++;
        },
      );

      await Future<void>.delayed(const Duration(milliseconds: 40));
      interrupts.add(null);

      final code = await exitCodeFuture.timeout(const Duration(seconds: 5));
      await interrupts.close();

      expect(code, 130);
      expect(observedToken?.isCrawlStopped, isTrue);
      expect(pauseCalls, greaterThanOrEqualTo(1));
      expect(output.toString(), contains('getcomics resume'));
    });

    test('completes dry-run cleanly with exit code 0', () async {
      final output = StringBuffer();
      final code = await runBatchDownloadCli(
        config: const BatchDownloadConfig(query: 'venom', dryRun: true),
        output: output,
        tty: false,
        interrupts: const Stream<void>.empty(),
        runBatch: (
          config, {
          cancelToken,
          onProgress,
          waitForDownloads = true,
        }) async {
          final p = BatchDownloadProgress(
            query: config.query,
            phase: BatchPhase.completed,
            currentPage: 3,
            pagesFetched: 3,
            totalPages: 3,
            discoveredPosts: 120,
            discoveredFiles: 150,
            skippedCompletedFiles: 30,
          );
          onProgress?.call(p);
          return p;
        },
        taskSnapshot: () => const [],
        pauseAll: () {},
      );

      expect(code, 0);
      expect(output.toString(), contains('검색 전용: 3페이지, 120게시물, 150파일'));
    });
  });
}
