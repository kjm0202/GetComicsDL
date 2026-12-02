import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getcomics_app/main.dart';
import 'package:getcomics_app/state/core_providers.dart';
import 'package:getcomics_core/getcomics_core.dart';

class _FakeDataSource implements GetComicsDataSource {
  _FakeDataSource(this.posts);

  final List<ComicPost> posts;

  @override
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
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

void main() {
  testWidgets(
    'Tri-state post selection, sub-item accordion toggle, and select-all work',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1360, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final tempDir = Directory.systemTemp.createTempSync('gc_widget_test1_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final samplePosts = [
        ComicPost(
          id: 1001,
          title: 'Batman Pack Vol 1-2',
          slug: 'batman-pack',
          url: 'https://getcomics.org/dc/batman-pack/',
          publishedAt: DateTime(2026),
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
        ComicPost(
          id: 1002,
          title: 'Superman #1 (2026)',
          slug: 'superman-1',
          url: 'https://getcomics.org/dc/superman-1/',
          publishedAt: DateTime(2026),
          description: '',
          year: '2026',
          sizeLabel: '50 MB',
          categories: const [],
          items: const [
            DownloadItem(
              itemKey: '1002_0_sup',
              postId: 1002,
              postTitle: 'Superman #1 (2026)',
              label: 'Superman #1',
              sizeLabel: '50 MB',
              mirrors: [
                MirrorLink(
                  label: 'DOWNLOAD NOW',
                  rawUrl: 'https://getcomics.org/dls/sup1',
                  host: MirrorHost.mainServer,
                  support: MirrorSupport.supported,
                  defaultPriority: 0,
                ),
              ],
            ),
          ],
        ),
      ];

      final store = _InMemoryAppStateStore(
        initialTasks: [],
        downloadDir: tempDir.path,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appStateStoreProvider.overrideWithValue(store),
            dataSourceProvider.overrideWithValue(_FakeDataSource(samplePosts)),
          ],
          child: const GetComicsApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Search for "batman"
      await tester.enterText(find.byType(TextField).first, 'batman');
      await tester.tap(find.widgetWithText(FilledButton, '검색'));
      await tester.pumpAndSettle();

      expect(find.text('Batman Pack Vol 1-2'), findsOneWidget);
      expect(find.text('Superman #1 (2026)'), findsOneWidget);
      expect(find.text('선택 다운로드 (0개 파일)'), findsOneWidget);

      // Select all loaded -> 3 files (2 + 1)
      await tester.tap(find.text('전체 선택'));
      await tester.pumpAndSettle();
      expect(find.text('선택 다운로드 (3개 파일)'), findsOneWidget);

      // Expand first post accordion and uncheck Volume 2 -> 2 files remain, parent becomes tristate (null)
      await tester.tap(find.byKey(const ValueKey('expand_post_1001')));
      await tester.pumpAndSettle();
      expect(find.text('Volume 1'), findsOneWidget);
      expect(find.text('Volume 2'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('item_checkbox_1001_1_vol2')));
      await tester.pumpAndSettle();
      expect(find.text('선택 다운로드 (2개 파일)'), findsOneWidget);

      final firstPostCheckbox = tester.widget<Checkbox>(
        find.byType(Checkbox).first,
      );
      expect(firstPostCheckbox.value, isNull);

      // Clear selection
      await tester.tap(find.text('전체 선택'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('선택 해제'));
      await tester.pumpAndSettle();
      expect(find.text('선택 다운로드 (0개 파일)'), findsOneWidget);
    },
  );

  testWidgets(
    'DownloadPanel renders active multi-segment, completed, and DMCA failure details dialog',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1360, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final tempDir = Directory.systemTemp.createTempSync('gc_widget_test2_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final now = DateTime(2026, 12, 3, 6, 0);
      final tasks = [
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
          postId: 2,
          postTitle: 'Done Comic',
          postUrl: 'https://getcomics.org/2',
          itemKey: '2_0',
          itemLabel: 'Done Comic.cbz',
          resolvedFileName: 'Done Comic.cbz',
          targetPath: '${tempDir.path}/Done Comic.cbz',
          mirrors: const [],
          status: DownloadStatus.completed,
          activeMirrorHost: MirrorHost.pixeldrain,
          totalBytes: 20 * 1024 * 1024,
          downloadedBytes: 20 * 1024 * 1024,
          bytesPerSecond: 0,
          segments: const [],
          usedSegmentedDownload: false,
          attempts: const [],
          createdAt: now,
          updatedAt: now,
          completedAt: now,
        ),
        DownloadTask(
          id: 't3',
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
        initialTasks: tasks,
        downloadDir: tempDir.path,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appStateStoreProvider.overrideWithValue(store),
            dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
          ],
          child: const GetComicsApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Main Server · 4스레드'), findsOneWidget);
      expect(find.text('DMCA / 삭제됨'), findsOneWidget);
      expect(find.text('폴더 열기'), findsOneWidget);

      await tester.tap(find.text('실패 상세'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Removed due to DMCA notice'), findsOneWidget);
      expect(find.textContaining('HTTP 451'), findsOneWidget);

      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
    },
  );
}
