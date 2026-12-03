import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../cli_renderer.dart';
import '../selection_parser.dart';
import 'batch_command.dart';

class DownloadCommand extends Command<int> {
  DownloadCommand({this.batchExecute}) {
    argParser
      ..addOption('page', abbr: 'p', defaultsTo: '1', help: '시작 페이지 번호')
      ..addOption('limit', abbr: 'l', defaultsTo: '20', help: '페이지당 결과 수')
      ..addFlag('all', abbr: 'a', negatable: false, help: '현재 페이지 결과 전체 다운로드')
      ..addFlag(
        'interactive',
        abbr: 'i',
        negatable: false,
        help: '대화형으로 게시물/하위 파일 선택',
      )
      ..addOption('out', abbr: 'o', help: '저장 폴더 경로')
      ..addOption(
        'organize',
        defaultsTo: 'post',
        allowed: ['flat', 'query', 'post', 'query-post'],
        help: '폴더 정리 방식 (flat, query, post, query-post)',
      )
      ..addOption('concurrency', abbr: 'c', defaultsTo: '3', help: '동시 다운로드 파일 수 (1~6)')
      ..addOption('segments', abbr: 's', defaultsTo: '4', help: '파일당 멀티 커넥션 수 (1~8)')
      ..addOption(
        'duplicate',
        defaultsTo: 'skip',
        allowed: ['skip', 'overwrite', 'rename'],
        help: '중복 파일 처리 정책 (skip, overwrite, rename)',
      )
      ..addFlag('notify', defaultsTo: true, help: '완료 시 OS 알림 표시')
      ..addFlag('bell', negatable: false, help: '완료 시 터미널 벨(\\a) 울림');
    addAllPagesOption(argParser);
  }

  final BatchCliExecute? batchExecute;

  @override
  String get name => 'download';

  @override
  String get description => '키워드로 검색한 뒤 선택하거나 전체 선택하여 다운로드합니다.';

  @override
  String get invocation => '${runner?.executableName} download <keyword>';

  @override
  Future<int> run() async {
    final rest = argResults?.rest ?? const [];
    if (rest.isEmpty) {
      usageException('검색할 키워드를 입력하세요.');
    }
    final query = rest.join(' ');
    if (argResults?['all-pages'] as bool? ?? false) {
      try {
        return await runAllPagesDownload(
          argResults!,
          execute: batchExecute,
          query: query,
        );
      } on FormatException catch (error) {
        usageException(error.message);
      }
    }
    var page = int.tryParse(argResults?['page'] as String? ?? '1') ?? 1;
    final limit = int.tryParse(argResults?['limit'] as String? ?? '20') ?? 20;
    final downloadAll = argResults?['all'] as bool? ?? false;
    final outDir = argResults?['out'] as String?;
    final organize = _parseOrganize(argResults?['organize'] as String?);
    final concurrency =
        int.tryParse(argResults?['concurrency'] as String? ?? '3') ?? 3;
    final segments =
        int.tryParse(argResults?['segments'] as String? ?? '4') ?? 4;
    final dupPolicy = _parseDuplicate(argResults?['duplicate'] as String?);
    final notifyEnabled = argResults?['notify'] as bool? ?? true;
    final bell = argResults?['bell'] as bool? ?? false;

    final store = SembastAppStateStore();
    await store.init();
    final completedKeys = await store.loadCompletedItemKeys();

    final notificationService = notifyEnabled
        ? ProcessOsNotificationService(terminalBell: bell)
        : const NoopNotificationService();

    final manager = DownloadManager(
      store: store,
      notificationService: notificationService,
    );
    await manager.initialize();

    await manager.updateSettings(
      manager.settings.copyWith(
        downloadDirectory: outDir ?? manager.settings.downloadDirectory,
        organizeMode: organize,
        duplicatePolicy: dupPolicy,
        maxConcurrentFiles: concurrency,
        segmentsPerFile: segments,
      ),
    );

    final api = FallbackGetComicsDataSource();
    try {
      final selectedItems = <DownloadItem>[];
      final postsById = <int, ComicPost>{};

      if (downloadAll) {
        final res = await api.search(query, page: page, perPage: limit);
        if (res.posts.isEmpty) {
          stdout.writeln('검색 결과가 없습니다.');
          return 0;
        }
        for (final p in res.posts) {
          postsById[p.id] = p;
          selectedItems.addAll(p.items);
        }
        stdout.writeln(
          '검색 "$query" ${res.page}페이지 전체 선택: ${res.posts.length}개 게시물 / ${selectedItems.length}개 파일',
        );
      } else {
        while (true) {
          final res = await api.search(query, page: page, perPage: limit);
          for (final p in res.posts) {
            postsById[p.id] = p;
          }
          stdout.writeln(
            '\n검색어 "$query" — 총 ${res.totalItems}건 (${res.page}/${res.totalPages} 페이지)\n',
          );
          CliRenderer.printPostsTable(
            res.posts,
            completedItemKeys: completedKeys,
          );
          if (res.posts.isEmpty) return 0;

          while (true) {
            stdout.write(
              '\n선택 [번호(1,3-5 | 2.1,2.2) | all | expand <번호> | next | prev | q]: ',
            );
            final line = stdin.readLineSync();
            if (line == null || line.trim().toLowerCase() == 'q') {
              return 0;
            }
            final cmd = line.trim();
            if (cmd.toLowerCase() == 'next') {
              if (res.hasNextPage) {
                page++;
                break;
              }
              stdout.writeln('마지막 페이지입니다.');
              continue;
            }
            if (cmd.toLowerCase() == 'prev') {
              if (page > 1) {
                page--;
                break;
              }
              stdout.writeln('첫 페이지입니다.');
              continue;
            }
            if (cmd.toLowerCase().startsWith('expand ')) {
              final num = int.tryParse(cmd.substring(7).trim());
              if (num != null && num >= 1 && num <= res.posts.length) {
                CliRenderer.printPostItems(
                  res.posts[num - 1],
                  completedItemKeys: completedKeys,
                  postNumber: num,
                );
              } else {
                stdout.writeln('올바른 게시물 번호를 입력하세요.');
              }
              continue;
            }
            final parsed = SelectionParser.parseSelection(cmd, res.posts);
            if (parsed.isEmpty) {
              stdout.writeln('선택된 항목이 없습니다. 다시 입력하세요.');
              continue;
            }
            selectedItems.addAll(parsed);
            break;
          }
          if (selectedItems.isNotEmpty) break;
        }
      }

      stdout.writeln(
        '다운로드 시작 (${selectedItems.length}개 파일, 저장 위치: ${manager.settings.downloadDirectory})\n',
      );
      final tasks = await manager.enqueueItems(
        selectedItems,
        postsById: postsById,
        searchQuery: query,
      );
      return await runDownloadBatch(manager: manager, initialTasks: tasks);
    } finally {
      api.close();
      await manager.dispose();
      await store.close();
    }
  }

  static FolderOrganizeMode _parseOrganize(String? val) => switch (val) {
        'flat' => FolderOrganizeMode.flat,
        'query' => FolderOrganizeMode.byQuery,
        'query-post' => FolderOrganizeMode.byQueryAndPost,
        _ => FolderOrganizeMode.byPost,
      };

  static DuplicatePolicy _parseDuplicate(String? val) => switch (val) {
        'overwrite' => DuplicatePolicy.overwrite,
        'rename' => DuplicatePolicy.rename,
        _ => DuplicatePolicy.skip,
      };
}
