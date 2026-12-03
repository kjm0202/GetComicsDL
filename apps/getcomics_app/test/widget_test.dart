import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getcomics_app/main.dart';
import 'package:getcomics_app/state/core_providers.dart';
import 'package:getcomics_app/ui/adaptive/adaptive.dart';
import 'package:getcomics_app/ui/platform_style.dart';
import 'package:getcomics_core/getcomics_core.dart';

class _FakeDataSource implements GetComicsDataSource {
  _FakeDataSource(this.posts, {this.pages});

  final List<ComicPost> posts;
  final Map<int, List<ComicPost>>? pages;

  @override
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    if (pages != null) {
      final pagePosts = pages![page] ?? const [];
      final total = pages!.values.fold<int>(0, (s, l) => s + l.length);
      return SearchResultPage(
        query: query,
        page: page,
        perPage: perPage,
        totalItems: total,
        totalPages: pages!.length,
        posts: pagePosts,
      );
    }
    return SearchResultPage(
      query: query,
      page: page,
      perPage: perPage,
      totalItems: posts.length,
      totalPages: 1,
      posts: posts,
    );
  }

  @override
  Future<ComicPost?> getPostById(int id) async =>
      posts.where((p) => p.id == id).firstOrNull;

  @override
  Future<ComicPost?> getPostByUrl(String url) async =>
      posts.where((p) => p.url == url).firstOrNull;

  @override
  void close() {}
}

class _InMemoryAppStateStore implements AppStateStore {
  _InMemoryAppStateStore({
    required this.initialTasks,
    required String downloadDir,
  }) : _settings = AppSettings(downloadDirectory: downloadDir);

  final List<DownloadTask> initialTasks;
  AppSettings _settings;
  final List<HistoryEntry> _history = [];

  @override
  Future<void> init() async {}

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<List<DownloadTask>> loadTasks() async => List.of(initialTasks);

  @override
  Future<void> saveTask(DownloadTask task) async {
    final idx = initialTasks.indexWhere((t) => t.id == task.id);
    if (idx == -1) {
      initialTasks.insert(0, task);
    } else {
      initialTasks[idx] = task;
    }
  }

  @override
  Future<void> saveTasks(List<DownloadTask> tasks) async {
    for (final task in tasks) {
      await saveTask(task);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    initialTasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> clearCompletedTasks() async {
    initialTasks.removeWhere((t) => t.status == DownloadStatus.completed);
  }

  @override
  Future<List<DownloadTask>> recoverInterruptedTasks() async =>
      List.of(initialTasks);

  @override
  Future<List<HistoryEntry>> loadHistory({String? query, int limit = 200}) async =>
      List.of(_history);

  @override
  Future<void> addHistory(HistoryEntry entry) async => _history.add(entry);

  @override
  Future<bool> hasCompletedItem(int postId, String itemKey) async => false;

  @override
  Future<Set<String>> loadCompletedItemKeys() async => const {};

  @override
  Future<void> deleteHistoryEntry(String id) async {}

  @override
  Future<void> clearHistory() async => _history.clear();

  @override
  Future<void> close() async {}
}

class _FixedUiStyleNotifier extends UiStyleNotifier {
  _FixedUiStyleNotifier(this.initialStyle);
  final UiStyle initialStyle;

  @override
  UiStyle build() => initialStyle;
}

void main() {
  setUp(() {
    adaptiveUseNativePlatformViews = false;
  });

  tearDown(() {
    adaptiveUseNativePlatformViews = true;
  });

  for (final style in UiStyle.values) {
    testWidgets(
      '[${style.name}] Tri-state selection, accordion toggle, and DMCA details dialog work',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final tempDir = Directory.systemTemp.createTempSync('gc_ui_${style.name}_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final now = DateTime(2026, 12, 3, 6, 0);
        final samplePosts = [
          ComicPost(
            id: 1001,
            title: 'Batman Pack Vol 1-2',
            slug: 'batman-pack',
            url: 'https://getcomics.org/dc/batman-pack/',
            publishedAt: now,
            description: '',
            year: '2026',
            sizeLabel: '200 MB',
            categories: const [],
            items: const [
              DownloadItem(
                itemKey: '1001_0_vol1',
                postId: 1001,
                postTitle: 'Batman Pack Vol 1-2',
                label: 'Volume 1',
                sizeLabel: '100 MB',
                mirrors: [
                  MirrorLink(
                    label: 'DOWNLOAD NOW',
                    rawUrl: 'https://getcomics.org/dls/v1',
                    host: MirrorHost.mainServer,
                    support: MirrorSupport.supported,
                    defaultPriority: 0,
                  ),
                ],
              ),
              DownloadItem(
                itemKey: '1001_1_vol2',
                postId: 1001,
                postTitle: 'Batman Pack Vol 1-2',
                label: 'Volume 2',
                sizeLabel: '100 MB',
                mirrors: [
                  MirrorLink(
                    label: 'PIXELDRAIN',
                    rawUrl: 'https://pixeldrain.com/u/v2',
                    host: MirrorHost.pixeldrain,
                    support: MirrorSupport.supported,
                    defaultPriority: 2,
                  ),
                ],
              ),
            ],
          ),
        ];

        final initialTasks = [
          DownloadTask(
            id: 't1',
            postId: 1,
            postTitle: 'Active Comic',
            postUrl: 'https://getcomics.org/1',
            itemKey: '1_0',
            itemLabel: 'Active Comic.cbz',
            resolvedFileName: 'Active Comic.cbz',
            mirrors: const [],
            status: DownloadStatus.downloading,
            activeMirrorHost: MirrorHost.mainServer,
            totalBytes: 100 * 1024 * 1024,
            downloadedBytes: 50 * 1024 * 1024,
            bytesPerSecond: 5 * 1024 * 1024,
            segments: const [],
            usedSegmentedDownload: true,
            activeConnections: 4,
            attempts: const [],
            createdAt: now,
            updatedAt: now,
          ),
          DownloadTask(
            id: 't2',
            postId: 3,
            postTitle: 'Removed Comic',
            postUrl: 'https://getcomics.org/3',
            itemKey: '3_0',
            itemLabel: 'Removed Comic.cbz',
            mirrors: const [],
            status: DownloadStatus.failedDmca,
            downloadedBytes: 0,
            bytesPerSecond: 0,
            segments: const [],
            usedSegmentedDownload: false,
            errorSummary: 'DMCA 또는 삭제로 인해 모든 자동 미러에서 다운로드할 수 없습니다',
            attempts: [
              MirrorAttempt(
                host: MirrorHost.mainServer,
                label: 'DOWNLOAD NOW',
                rawUrl: 'https://getcomics.org/dls/dead',
                reason: MirrorFailureReason.dmcaOrRemoved,
                httpStatus: 451,
                message: 'Removed due to DMCA notice',
                timestamp: now,
              ),
            ],
            createdAt: now,
            updatedAt: now,
          ),
        ];

        final store = _InMemoryAppStateStore(
          initialTasks: initialTasks,
          downloadDir: tempDir.path,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(() => _FixedUiStyleNotifier(style)),
              appStateStoreProvider.overrideWithValue(store),
              dataSourceProvider.overrideWithValue(_FakeDataSource(samplePosts)),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Main Server · 4스레드'), findsOneWidget);
        expect(find.text('DMCA / 삭제됨'), findsOneWidget);

        // Search
        await tester.enterText(find.byType(EditableText).first, 'batman');
        await tester.tap(find.text('검색').last);
        await tester.pumpAndSettle();

        expect(find.text('Batman Pack Vol 1-2'), findsOneWidget);

        // Select all -> 2 files
        await tester.tap(find.text('전체 선택'));
        await tester.pumpAndSettle();
        expect(find.text('선택 다운로드 (2개 파일)'), findsOneWidget);

        // Expand accordion and uncheck Volume 2
        await tester.tap(find.byKey(const ValueKey('expand_post_1001')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('item_checkbox_1001_1_vol2')));
        await tester.pumpAndSettle();
        expect(find.text('선택 다운로드 (1개 파일)'), findsOneWidget);

        // Open DMCA failure detail dialog
        await tester.tap(find.text('실패 상세'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Removed due to DMCA notice'), findsOneWidget);
        await tester.tap(find.text('닫기'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      '[${style.name}] Batch download dialog crawls multiple pages and shows live banner',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final tempDir =
            Directory.systemTemp.createTempSync('gc_batch_ui_${style.name}_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final now = DateTime(2026, 12, 3, 6, 0);
        final page1Post = ComicPost(
          id: 2001,
          title: 'Venom #1 (2026)',
          slug: 'venom-1',
          url: 'https://getcomics.org/marvel/venom-1/',
          publishedAt: now,
          description: '',
          categories: const [],
          items: const [
            DownloadItem(
              itemKey: '2001_0_venom1',
              postId: 2001,
              postTitle: 'Venom #1 (2026)',
              label: 'Venom #1.cbz',
              mirrors: [
                MirrorLink(
                  label: 'TERABOX',
                  rawUrl: 'https://1024terabox.com/s/v1',
                  host: MirrorHost.terabox,
                  support: MirrorSupport.requiresLogin,
                  defaultPriority: 90,
                ),
              ],
            ),
          ],
        );
        final page2Post = ComicPost(
          id: 2002,
          title: 'Venom #2 (2026)',
          slug: 'venom-2',
          url: 'https://getcomics.org/marvel/venom-2/',
          publishedAt: now,
          description: '',
          categories: const [],
          items: const [
            DownloadItem(
              itemKey: '2002_0_venom2',
              postId: 2002,
              postTitle: 'Venom #2 (2026)',
              label: 'Venom #2.cbz',
              mirrors: [
                MirrorLink(
                  label: 'TERABOX',
                  rawUrl: 'https://1024terabox.com/s/v2',
                  host: MirrorHost.terabox,
                  support: MirrorSupport.requiresLogin,
                  defaultPriority: 90,
                ),
              ],
            ),
          ],
        );

        final store = _InMemoryAppStateStore(
          initialTasks: [],
          downloadDir: tempDir.path,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(() => _FixedUiStyleNotifier(style)),
              appStateStoreProvider.overrideWithValue(store),
              dataSourceProvider.overrideWithValue(
                _FakeDataSource(
                  const [],
                  pages: {
                    1: [page1Post],
                    2: [page2Post],
                  },
                ),
              ),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Search "venom"
        await tester.enterText(find.byType(EditableText).first, 'venom');
        await tester.tap(find.text('검색').last);
        await tester.pumpAndSettle();
        expect(find.text('Venom #1 (2026)'), findsOneWidget);

        // Open batch download dialog
        await tester.tap(find.text('배치 다운로드'));
        await tester.pumpAndSettle();
        expect(find.text('배치 다운로드 시작'), findsOneWidget);

        // Set page delay to 0 ms for instant test execution
        await tester.enterText(
          find.byKey(const ValueKey('batch_delay_ms_field')),
          '0',
        );
        await tester.tap(find.text('배치 다운로드 시작'));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pumpAndSettle();

        // BatchProgressBanner should reflect both pages crawled and 2 files enqueued
        expect(find.text('배치: "venom"'), findsOneWidget);
        expect(find.textContaining('페이지 2/2'), findsOneWidget);
        expect(find.textContaining('큐 등록 2개'), findsOneWidget);
        expect(find.text('배치 완료'), findsOneWidget);

        // Dismiss banner
        await tester.tap(find.text('닫기'));
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.text('배치: "venom"'), findsNothing);
      },
    );
  }
}
