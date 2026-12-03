import 'dart:async';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../batch_cli_renderer.dart';

typedef BatchCliExecute = Future<int> Function(BatchCliOptions options);

/// Options shared by `batch` and `download --all-pages`.
final class BatchCliOptions {
  const BatchCliOptions({
    required this.config,
    required this.concurrency,
    required this.segments,
    required this.notify,
    required this.bell,
  });

  final BatchDownloadConfig config;
  final int concurrency;
  final int segments;
  final bool notify;
  final bool bell;

  factory BatchCliOptions.parse(ArgResults args, {String? query}) {
    final keyword = (query ?? args.rest.join(' ')).trim();
    if (keyword.isEmpty) {
      throw const FormatException('검색할 키워드를 입력하세요.');
    }

    String? read(String name) =>
        args.options.contains(name) ? args[name] as String? : null;
    bool flag(String name, bool fallback) =>
        args.options.contains(name) ? args[name] as bool : fallback;
    bool wasParsed(String name) =>
        args.options.contains(name) && args.wasParsed(name);

    int parseInt(String name, String value, {int minimum = 1}) {
      final parsed = int.tryParse(value);
      if (parsed == null || parsed < minimum) {
        throw FormatException('--$name: $minimum 이상의 정수를 입력하세요.');
      }
      return parsed;
    }

    int integer(String name, int fallback, {int minimum = 1}) =>
        parseInt(name, read(name) ?? '$fallback', minimum: minimum);
    int? optionalInt(String name) {
      final value = read(name);
      return value == null ? null : parseInt(name, value);
    }

    if (wasParsed('start-page') && wasParsed('page')) {
      throw const FormatException('--start-page와 --page는 동시에 지정할 수 없습니다.');
    }
    final pageName = wasParsed('start-page')
        ? 'start-page'
        : wasParsed('page')
            ? 'page'
            : args.options.contains('start-page')
                ? 'start-page'
                : 'page';

    final rawPerPage = wasParsed('per-page')
        ? read('per-page')!
        : wasParsed('limit')
            ? read('limit')!
            : read('per-page') ?? '50';
    final parsedPerPage = int.tryParse(rawPerPage);
    if (parsedPerPage == null) {
      throw const FormatException('--per-page: 정수를 입력하세요.');
    }

    final organize = switch (read('organize') ?? 'query-post') {
      'flat' => FolderOrganizeMode.flat,
      'query' => FolderOrganizeMode.byQuery,
      'post' => FolderOrganizeMode.byPost,
      'query-post' => FolderOrganizeMode.byQueryAndPost,
      _ => throw const FormatException('--organize: 잘못된 정리 방식입니다.'),
    };
    final duplicate = switch (read('duplicate') ?? 'skip') {
      'skip' => DuplicatePolicy.skip,
      'overwrite' => DuplicatePolicy.overwrite,
      'rename' => DuplicatePolicy.rename,
      _ => throw const FormatException('--duplicate: 잘못된 중복 처리 방식입니다.'),
    };
    final directory = read('out');
    if (directory != null && directory.trim().isEmpty) {
      throw const FormatException('--out: 다운로드 경로를 입력하세요.');
    }

    return BatchCliOptions(
      config: BatchDownloadConfig(
        query: keyword,
        startPage: integer(pageName, 1),
        maxPages: optionalInt('max-pages'),
        maxPosts: optionalInt('max-posts'),
        maxFiles: optionalInt('max-files'),
        perPage: parsedPerPage.clamp(1, 100),
        pageDelay: Duration(milliseconds: integer('delay-ms', 500, minimum: 0)),
        dryRun: flag('dry-run', false),
        skipCompleted: flag('skip-completed', true),
        skipUnsupportedOnly: flag('skip-unsupported', false),
        stopOnPageError: flag('stop-on-error', false),
        organizeModeOverride: organize,
        downloadDirectoryOverride: directory,
        duplicatePolicyOverride: duplicate,
      ),
      concurrency: integer('concurrency', 3),
      segments: integer('segments', 4),
      notify: flag('notify', true),
      bell: flag('bell', false),
    );
  }
}

/// Registers multi-page crawl options without clobbering existing options on [DownloadCommand].
void addBatchCrawlOptions(
  ArgParser parser, {
  bool startPageAbbreviation = true,
}) {
  if (!parser.options.containsKey('start-page')) {
    parser.addOption(
      'start-page',
      abbr: startPageAbbreviation ? 'p' : null,
      defaultsTo: '1',
      help: '크롤링 시작 페이지',
    );
  }
  if (!parser.options.containsKey('max-pages')) {
    parser.addOption('max-pages', help: '최대 검색 페이지 수 (미지정 시 전체 페이지)');
  }
  if (!parser.options.containsKey('max-posts')) {
    parser.addOption('max-posts', help: '최대 발견 게시물 수');
  }
  if (!parser.options.containsKey('max-files')) {
    parser.addOption('max-files', help: '최대 다운로드 파일 수');
  }
  if (!parser.options.containsKey('per-page')) {
    parser.addOption(
      'per-page',
      defaultsTo: '50',
      help: '페이지당 게시물 수 (1~100)',
    );
  }
  if (!parser.options.containsKey('delay-ms')) {
    parser.addOption(
      'delay-ms',
      defaultsTo: '500',
      help: '페이지 요청 간격 (밀리초)',
    );
  }
  if (!parser.options.containsKey('dry-run')) {
    parser.addFlag(
      'dry-run',
      negatable: false,
      help: '다운로드 없이 전체 검색 및 대상 수만 집계',
    );
  }
  if (!parser.options.containsKey('skip-completed')) {
    parser.addFlag(
      'skip-completed',
      defaultsTo: true,
      help: '이미 다운로드 완료된 항목 건너뛰기',
    );
  }
  if (!parser.options.containsKey('skip-unsupported')) {
    parser.addFlag(
      'skip-unsupported',
      defaultsTo: false,
      help: '자동 다운로드 지원 미러가 없는 항목 건너뛰기',
    );
  }
  if (!parser.options.containsKey('stop-on-error')) {
    parser.addFlag(
      'stop-on-error',
      defaultsTo: false,
      help: '검색 페이지 오류 발생 시 즉시 중단',
    );
  }
}

void addBatchTransferOptions(ArgParser parser) {
  if (!parser.options.containsKey('out')) {
    parser.addOption('out', abbr: 'o', help: '저장 폴더 경로');
  }
  if (!parser.options.containsKey('organize')) {
    parser.addOption(
      'organize',
      defaultsTo: 'query-post',
      allowed: ['flat', 'query', 'post', 'query-post'],
      help: '폴더 정리 방식 (flat, query, post, query-post)',
    );
  }
  if (!parser.options.containsKey('concurrency')) {
    parser.addOption(
      'concurrency',
      abbr: 'c',
      defaultsTo: '3',
      help: '동시 다운로드 파일 수 (1~6)',
    );
  }
  if (!parser.options.containsKey('segments')) {
    parser.addOption(
      'segments',
      abbr: 's',
      defaultsTo: '4',
      help: '파일당 멀티 커넥션 수 (1~8)',
    );
  }
  if (!parser.options.containsKey('duplicate')) {
    parser.addOption(
      'duplicate',
      defaultsTo: 'skip',
      allowed: ['skip', 'overwrite', 'rename'],
      help: '중복 파일 처리 정책 (skip, overwrite, rename)',
    );
  }
  if (!parser.options.containsKey('notify')) {
    parser.addFlag('notify', defaultsTo: true, help: '완료 시 OS 알림 표시');
  }
  if (!parser.options.containsKey('bell')) {
    parser.addFlag('bell', negatable: false, help: '완료 시 터미널 벨(\\a) 울림');
  }
}

final class BatchCommand extends Command<int> {
  BatchCommand({BatchCliExecute? execute})
      : _execute = execute ?? defaultBatchCliExecutor {
    addBatchCrawlOptions(argParser);
    addBatchTransferOptions(argParser);
  }

  final BatchCliExecute _execute;

  @override
  String get name => 'batch';

  @override
  String get description => '키워드 검색 결과의 모든 페이지를 순회하며 자동으로 일괄 다운로드합니다.';

  @override
  String get invocation =>
      '${runner?.executableName ?? 'getcomics'} batch [옵션] <keyword>';

  @override
  Future<int> run() async {
    final BatchCliOptions options;
    try {
      options = BatchCliOptions.parse(argResults!);
    } on FormatException catch (error) {
      usageException(error.message);
    }
    return _execute(options);
  }
}

/// Registers `--all-pages` and batch crawl flags on [DownloadCommand].
void addAllPagesOption(ArgParser parser) {
  parser.addFlag(
    'all-pages',
    negatable: false,
    help: '모든 검색 결과 페이지를 자동으로 순회하며 일괄 다운로드',
  );
  addBatchCrawlOptions(parser, startPageAbbreviation: false);
}

/// Delegates `download --all-pages` to the shared batch CLI executor.
Future<int> runAllPagesDownload(
  ArgResults args, {
  BatchCliExecute? execute,
  String? query,
}) {
  final executor = execute ?? defaultBatchCliExecutor;
  return executor(BatchCliOptions.parse(args, query: query));
}

final class BatchCliSession {
  const BatchCliSession({
    required this.downloader,
    required this.taskSnapshot,
    required this.pauseAll,
    required this.close,
  });

  final BatchDownloader downloader;
  final List<BatchCliTask> Function() taskSnapshot;
  final FutureOr<void> Function() pauseAll;
  final FutureOr<void> Function() close;
}

typedef BatchCliSessionFactory = FutureOr<BatchCliSession> Function(
  BatchCliOptions options,
);

BatchCliExecute createBatchCliExecutor(BatchCliSessionFactory openSession) {
  return (options) async {
    final session = await openSession(options);
    try {
      return await runBatchDownloadCli(
        config: options.config,
        runBatch: session.downloader.run,
        taskSnapshot: session.taskSnapshot,
        pauseAll: session.pauseAll,
        // Avoid double bell when OS NotificationService already handles bell.
        bell: options.bell && !options.notify,
      );
    } finally {
      await session.close();
    }
  };
}

/// Default production CLI runtime wiring [SembastAppStateStore],
/// [DownloadManager], [FallbackGetComicsDataSource], and [BatchDownloader].
final BatchCliExecute defaultBatchCliExecutor = createBatchCliExecutor(
  (options) async {
    final store = SembastAppStateStore();
    await store.init();
    final notificationService = options.notify
        ? ProcessOsNotificationService(terminalBell: options.bell)
        : const NoopNotificationService();
    final manager = DownloadManager(
      store: store,
      notificationService: notificationService,
    );
    await manager.initialize();
    await manager.updateSettings(
      manager.settings.copyWith(
        downloadDirectory:
            options.config.downloadDirectoryOverride ??
                manager.settings.downloadDirectory,
        organizeMode:
            options.config.organizeModeOverride ??
                manager.settings.organizeMode,
        duplicatePolicy:
            options.config.duplicatePolicyOverride ??
                manager.settings.duplicatePolicy,
        maxConcurrentFiles: options.concurrency,
        segmentsPerFile: options.segments,
      ),
    );
    final api = FallbackGetComicsDataSource();
    final downloader = BatchDownloader(
      dataSource: api,
      downloadManager: manager,
      store: store,
    );
    return BatchCliSession(
      downloader: downloader,
      taskSnapshot: () => [
        for (final task in manager.tasks) BatchCliTask.fromDownloadTask(task),
      ],
      pauseAll: manager.pauseAll,
      close: () async {
        api.close();
        await manager.dispose();
        await store.close();
      },
    );
  },
);
