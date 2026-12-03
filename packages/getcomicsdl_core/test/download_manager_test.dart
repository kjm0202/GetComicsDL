import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _RecordingNotificationService implements NotificationService {
  final events = <DownloadNotificationEvent>[];

  @override
  Future<void> notify(DownloadNotificationEvent event) async {
    events.add(event);
  }
}

void main() {
  group('DownloadManager & SegmentedDownloader', () {
    late HttpServer server;
    late String baseUrl;
    late Directory tempDir;

    // 1.5 MB deterministic payload
    final payload = Uint8List.fromList(
      List<int>.generate(1536 * 1024, (i) => (i * 17 + 5) & 0xff),
    );
    final payloadHash = sha256.convert(payload).toString();
    var rangeRequestsObserved = 0;
    var simulate429OnRange = false;
    var throttleMsPerChunk = 0;

    setUpAll(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://127.0.0.1:${server.port}';

      server.listen((req) async {
        final path = req.uri.path;
        if (path == '/html-dmca') {
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.html;
          req.response.write('<html><body>DMCA Removed</body></html>');
          await req.response.close();
          return;
        }
        if (path == '/comic-ok.cbz') {
          final rangeHeader = req.headers.value(HttpHeaders.rangeHeader);
          req.response.headers.contentType = ContentType.binary;
          req.response.headers.set('Accept-Ranges', 'bytes');
          req.response.headers.set('ETag', '"comic-v1"');

          if (req.method == 'HEAD') {
            req.response.contentLength = payload.length;
            await req.response.close();
            return;
          }

          if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
            rangeRequestsObserved++;
            if (simulate429OnRange) {
              req.response.statusCode = 429;
              await req.response.close();
              return;
            }
            final spec = rangeHeader.substring(6).split('-');
            final start = int.parse(spec[0]);
            final end =
                spec[1].isEmpty ? payload.length - 1 : int.parse(spec[1]);
            final slice = Uint8List.sublistView(payload, start, end + 1);
            req.response.statusCode = 206;
            req.response.headers.set(
              HttpHeaders.contentRangeHeader,
              'bytes $start-$end/${payload.length}',
            );
            req.response.contentLength = slice.length;
            const chunkSize = 64 * 1024;
            for (var off = 0; off < slice.length; off += chunkSize) {
              if (throttleMsPerChunk > 0) {
                await Future<void>.delayed(
                  Duration(milliseconds: throttleMsPerChunk),
                );
              }
              final next = (off + chunkSize).clamp(0, slice.length);
              try {
                req.response.add(Uint8List.sublistView(slice, off, next));
                await req.response.flush();
              } catch (_) {
                return;
              }
            }
            await req.response.close();
            return;
          }

          req.response.contentLength = payload.length;
          req.response.add(payload);
          await req.response.close();
          return;
        }

        req.response.statusCode = 404;
        await req.response.close();
      });
    });

    tearDownAll(() async {
      await server.close(force: true);
    });

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('gc_dm_test_');
      rangeRequestsObserved = 0;
      simulate429OnRange = false;
      throttleMsPerChunk = 0;
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('multi-segment download falls back from DMCA mirror, verifies SHA-256, notifies & skips duplicate', () async {
      final stateDir = p.join(tempDir.path, 'state');
      final dlDir = p.join(tempDir.path, 'downloads');
      final store = SembastAppStateStore(
        stateDirectory: stateDir,
        fallbackDownloadDir: dlDir,
      );
      final notifier = _RecordingNotificationService();
      final manager = DownloadManager(
        store: store,
        notificationService: notifier,
      );
      await manager.initialize();
      await manager.updateSettings(
        manager.settings.copyWith(
          downloadDirectory: dlDir,
          segmentsPerFile: 4,
          minSegmentedBytes: 64 * 1024, // enable segmented mode for 1.5 MB test file
          organizeMode: FolderOrganizeMode.byPost,
        ),
      );

      final item = DownloadItem(
        itemKey: '101_0_batman',
        postId: 101,
        postTitle: 'Batman #1 (2026)',
        label: 'Batman #1 (2026)',
        mirrors: [
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/html-dmca',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
          MirrorLink(
            label: 'MIRROR SERVER',
            rawUrl: '$baseUrl/comic-ok.cbz',
            host: MirrorHost.mirrorServer,
            support: MirrorSupport.supported,
            defaultPriority: 1,
          ),
        ],
      );

      final done = Completer<void>();
      final sub = manager.tasksStream.listen((tasks) {
        if (tasks.isNotEmpty && tasks.first.status == DownloadStatus.completed) {
          if (!done.isCompleted) done.complete();
        }
      });

      await manager.enqueueItems(
        [item],
        postsById: const {},
        searchQuery: 'batman',
      );
      await done.future.timeout(const Duration(seconds: 15));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();

      final task = manager.tasks.first;
      expect(task.status, DownloadStatus.completed);
      expect(task.usedSegmentedDownload, isTrue);
      expect(task.activeMirrorHost, MirrorHost.mirrorServer);
      expect(task.attempts.length, 1);
      expect(task.attempts.first.reason, MirrorFailureReason.dmcaOrRemoved);
      expect(rangeRequestsObserved, greaterThanOrEqualTo(4));

      final savedFile = File(task.targetPath!);
      expect(savedFile.existsSync(), isTrue);
      expect(
        sha256.convert(savedFile.readAsBytesSync()).toString(),
        payloadHash,
      );

      expect(notifier.events, hasLength(1));
      expect(notifier.events.single.isBatchSummary, isTrue);

      // Re-enqueue same item -> must be skipped as duplicate
      final skipDone = Completer<void>();
      final sub2 = manager.tasksStream.listen((tasks) {
        if (tasks.first.status == DownloadStatus.skippedDuplicate &&
            !skipDone.isCompleted) {
          skipDone.complete();
        }
      });
      await manager.enqueueItems([item], postsById: const {});
      await skipDone.future.timeout(const Duration(seconds: 5));
      await sub2.cancel();

      await manager.dispose();
      await store.close();
    });

    test('automatically downgrades to single stream on 429 Range response', () async {
      simulate429OnRange = true;
      final store = SembastAppStateStore(
        stateDirectory: p.join(tempDir.path, 'state429'),
        fallbackDownloadDir: p.join(tempDir.path, 'dl429'),
      );
      final manager = DownloadManager(store: store);
      await manager.initialize();
      await manager.updateSettings(
        manager.settings.copyWith(
          segmentsPerFile: 4,
          minSegmentedBytes: 64 * 1024,
        ),
      );

      final item = DownloadItem(
        itemKey: '202_0_test',
        postId: 202,
        postTitle: 'Test 429 Fallback',
        label: 'Test 429 Fallback',
        mirrors: [
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/comic-ok.cbz',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
        ],
      );

      final done = Completer<void>();
      final sub = manager.tasksStream.listen((tasks) {
        if (tasks.isNotEmpty && tasks.first.status == DownloadStatus.completed) {
          if (!done.isCompleted) done.complete();
        }
      });
      await manager.enqueueItems([item], postsById: const {});
      await done.future.timeout(const Duration(seconds: 15));
      await sub.cancel();

      final savedFile = File(manager.tasks.first.targetPath!);
      expect(
        sha256.convert(savedFile.readAsBytesSync()).toString(),
        payloadHash,
      );

      await manager.dispose();
      await store.close();
    });

    test('recovers interrupted task across restart and resumes via Range to completion', () async {
      throttleMsPerChunk = 25;
      final stateDir = p.join(tempDir.path, 'state_resume');
      final dlDir = p.join(tempDir.path, 'dl_resume');

      final store1 = SembastAppStateStore(
        stateDirectory: stateDir,
        fallbackDownloadDir: dlDir,
      );
      final manager1 = DownloadManager(store: store1);
      await manager1.initialize();
      await manager1.updateSettings(
        manager1.settings.copyWith(
          segmentsPerFile: 4,
          minSegmentedBytes: 64 * 1024,
        ),
      );

      final item = DownloadItem(
        itemKey: '303_0_resume',
        postId: 303,
        postTitle: 'Resume Test',
        label: 'Resume Test',
        mirrors: [
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/comic-ok.cbz',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
        ],
      );

      final startedDownloading = Completer<void>();
      final sub1 = manager1.tasksStream.listen((tasks) {
        if (tasks.isNotEmpty &&
            tasks.first.status == DownloadStatus.downloading &&
            tasks.first.downloadedBytes > 128 * 1024 &&
            !startedDownloading.isCompleted) {
          startedDownloading.complete();
        }
      });

      await manager1.enqueueItems([item], postsById: const {});
      await startedDownloading.future.timeout(const Duration(seconds: 10));
      await manager1.pauseTask(manager1.tasks.first.id);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await sub1.cancel();

      expect(manager1.tasks.first.status, DownloadStatus.paused);
      expect(manager1.tasks.first.downloadedBytes, greaterThan(0));
      await manager1.dispose();
      await store1.close();

      // Restart with a fresh DownloadManager & store pointing to same stateDir
      throttleMsPerChunk = 0;
      final store2 = SembastAppStateStore(
        stateDirectory: stateDir,
        fallbackDownloadDir: dlDir,
      );
      final manager2 = DownloadManager(store: store2);
      await manager2.initialize();

      expect(manager2.tasks, hasLength(1));
      expect(manager2.tasks.first.status, DownloadStatus.paused);

      final resumedDone = Completer<void>();
      final sub2 = manager2.tasksStream.listen((tasks) {
        if (tasks.isNotEmpty &&
            tasks.first.status == DownloadStatus.completed &&
            !resumedDone.isCompleted) {
          resumedDone.complete();
        }
      });

      await manager2.resumeTask(manager2.tasks.first.id);
      await resumedDone.future.timeout(const Duration(seconds: 15));
      await sub2.cancel();

      final finalFile = File(manager2.tasks.first.targetPath!);
      expect(
        sha256.convert(finalFile.readAsBytesSync()).toString(),
        payloadHash,
      );

      await manager2.dispose();
      await store2.close();
    });

    test('classifies DMCA-only vs Browser-only failures accurately', () async {
      final store = SembastAppStateStore(
        stateDirectory: p.join(tempDir.path, 'state_fail'),
        fallbackDownloadDir: p.join(tempDir.path, 'dl_fail'),
      );
      final manager = DownloadManager(store: store);
      await manager.initialize();

      final dmcaItem = DownloadItem(
        itemKey: '401_0_dmca',
        postId: 401,
        postTitle: 'DMCA Post',
        label: 'DMCA Post',
        mirrors: [
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/html-dmca',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
        ],
      );

      final browserItem = DownloadItem(
        itemKey: '402_0_tb',
        postId: 402,
        postTitle: 'TeraBox Only Post',
        label: 'TeraBox Only Post',
        mirrors: const [
          MirrorLink(
            label: 'TERABOX',
            rawUrl: 'https://1024terabox.com/s/test123',
            host: MirrorHost.terabox,
            support: MirrorSupport.requiresLogin,
            defaultPriority: 90,
          ),
        ],
      );

      final allDone = Completer<void>();
      final sub = manager.tasksStream.listen((tasks) {
        if (tasks.length == 2 && tasks.every((t) => t.status.isTerminal)) {
          if (!allDone.isCompleted) allDone.complete();
        }
      });

      await manager.enqueueItems([dmcaItem, browserItem], postsById: const {});
      await allDone.future.timeout(const Duration(seconds: 10));
      await sub.cancel();

      final dmcaTask =
          manager.tasks.firstWhere((t) => t.postId == 401);
      final tbTask =
          manager.tasks.firstWhere((t) => t.postId == 402);

      expect(dmcaTask.status, DownloadStatus.failedDmca);
      expect(tbTask.status, DownloadStatus.failedBrowserRequired);

      await manager.dispose();
      await store.close();
    });
  });
}
