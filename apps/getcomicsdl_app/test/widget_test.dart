import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getcomicsdl/l10n/app_localizations.dart';
import 'package:getcomicsdl/l10n/l10n_extensions.dart';
import 'package:getcomicsdl/main.dart';
import 'package:getcomicsdl/platform/desktop_updates.dart';
import 'package:getcomicsdl/state/core_providers.dart';
import 'package:getcomicsdl/state/update_providers.dart';
import 'package:getcomicsdl/ui/adaptive/adaptive.dart';
import 'package:getcomicsdl/ui/platform_style.dart';
import 'package:getcomics_core/getcomics_core.dart';

class _TestUpdates extends DesktopUpdates {
  _TestUpdates({this.isAppImage = false});

  @override
  bool get available => true;
  @override
  final bool isAppImage;

  bool checks = false;
  bool downloads = false;
  int checkCount = 0;

  @override
  Future<void> initialize(Future<void> Function() pauseDownloads) async {}
  @override
  Future<UpdatePreferences> readNativePreferences() async =>
      (checks: checks, downloads: downloads);
  @override
  Future<void> setNativeChecks(bool enabled) async => checks = enabled;
  @override
  Future<void> setDownloads(bool enabled) async => downloads = enabled;
  @override
  Future<String?> check() async {
    checkCount++;
    return isAppImage ? '1.2.0' : null;
  }
}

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
    String? initialLanguageCode,
  }) : _settings = AppSettings(
         downloadDirectory: downloadDir,
         languageCode: initialLanguageCode,
       );

  final List<DownloadTask> initialTasks;
  AppSettings _settings;
  final List<HistoryEntry> _history = [];

  AppSettings get currentSettings => _settings;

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

        expect(find.text('Main Server · 4 threads'), findsOneWidget);
        expect(find.text('DMCA / Removed'), findsOneWidget);

        // Search
        await tester.enterText(find.byType(EditableText).first, 'batman');
        await tester.tap(find.text('Search').last);
        await tester.pumpAndSettle();

        expect(find.text('Batman Pack Vol 1-2'), findsOneWidget);

        // Select all -> 2 files
        await tester.tap(find.text('Select All'));
        await tester.pumpAndSettle();
        expect(find.text('Download Selected (2 files)'), findsOneWidget);

        // Expand accordion and uncheck Volume 2
        await tester.tap(find.byKey(const ValueKey('expand_post_1001')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('item_checkbox_1001_1_vol2')));
        await tester.pumpAndSettle();
        expect(find.text('Download Selected (1 file)'), findsOneWidget);

        // Open DMCA failure detail dialog
        await tester.tap(find.text('Failure Details'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Removed due to DMCA notice'), findsOneWidget);
        await tester.tap(find.text('Close'));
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
        await tester.tap(find.text('Search').last);
        await tester.pumpAndSettle();
        expect(find.text('Venom #1 (2026)'), findsOneWidget);

        // Open batch download dialog
        await tester.tap(find.text('Batch Download'));
        await tester.pumpAndSettle();
        expect(find.text('Start Batch Download'), findsOneWidget);

        // Set page delay to 0 ms for instant test execution
        await tester.enterText(
          find.byKey(const ValueKey('batch_delay_ms_field')),
          '0',
        );
        await tester.tap(find.text('Start Batch Download'));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pumpAndSettle();

        // BatchProgressBanner should reflect both pages crawled and 2 files enqueued
        expect(find.text('Batch: "venom"'), findsOneWidget);
        expect(find.textContaining('Pages 2/2'), findsOneWidget);
        expect(find.textContaining('Queued 2'), findsOneWidget);
        expect(find.text('Batch Complete'), findsOneWidget);

        // Dismiss banner
        await tester.tap(find.text('Close'));
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.text('Batch: "venom"'), findsNothing);
      },
    );
  }

  group('Software updates', () {
    testWidgets(
      'update settings reflect consent and allow manual checks while off',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final updates = _TestUpdates();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(
                () => _FixedUiStyleNotifier(UiStyle.macos),
              ),
              appStateStoreProvider.overrideWithValue(
                _InMemoryAppStateStore(
                  initialTasks: [],
                  initialLanguageCode: 'en',
                  downloadDir: Directory.systemTemp.path,
                ),
              ),
              dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
              desktopUpdatesProvider.overrideWithValue(updates),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        Finder toggle(String label) => find.byWidgetPredicate(
          (w) => w is AdaptiveSwitch && w.semanticLabel == label,
        );
        const checks = 'Automatically check for updates';
        const downloads = 'Automatically download updates';
        final checkButton = find.text('Check for updates now');
        await tester.ensureVisible(checkButton);
        expect(tester.widget<AdaptiveSwitch>(toggle(checks)).value, isFalse);
        expect(toggle(downloads), findsNothing);
        expect(updates.checkCount, 0);
        await tester.tap(checkButton);
        await tester.pumpAndSettle();
        expect(updates.checkCount, 1);
        expect(updates.checks, isFalse);
        tester.widget<AdaptiveSwitch>(toggle(checks)).onChanged(true);
        await tester.pumpAndSettle();
        expect(updates.checks, isTrue);
        tester.widget<AdaptiveSwitch>(toggle(downloads)).onChanged(true);
        await tester.pumpAndSettle();
        expect(updates.downloads, isTrue);
        tester.widget<AdaptiveSwitch>(toggle(checks)).onChanged(false);
        await tester.pumpAndSettle();
        expect(toggle(downloads), findsNothing);
        expect(updates.checkCount, 1);
      },
    );

    testWidgets('AppImage respects saved opt-out and offers a manual update', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1360, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final updates = _TestUpdates(isAppImage: true);
      final store = _InMemoryAppStateStore(
        initialTasks: [],
        initialLanguageCode: 'en',
        downloadDir: Directory.systemTemp.path,
      );
      await store.saveSettings(
        store.currentSettings.copyWith(checkForAppImageUpdates: false),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            uiStyleProvider.overrideWith(
              () => _FixedUiStyleNotifier(UiStyle.linux),
            ),
            appStateStoreProvider.overrideWithValue(store),
            dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
            desktopUpdatesProvider.overrideWithValue(updates),
          ],
          child: const GetComicsApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(updates.checkCount, 0);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final checkButton = find.text('Check for updates now');
      await tester.ensureVisible(checkButton);
      await tester.tap(checkButton);
      await tester.pumpAndSettle();
      expect(updates.checkCount, 1);
      expect(find.text('GetComicsDL 1.2.0'), findsOneWidget);
      expect(store.currentSettings.checkForAppImageUpdates, isFalse);
      final toggle = find.byWidgetPredicate(
        (w) =>
            w is AdaptiveSwitch &&
            w.semanticLabel == 'Automatically check for updates',
      );
      tester.widget<AdaptiveSwitch>(toggle).onChanged(true);
      await tester.pumpAndSettle();
      expect(store.currentSettings.checkForAppImageUpdates, isTrue);
    });
  });

  group('Localization', () {
    testWidgets(
      'first launch follows Korean OS locale when languageCode is null',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        tester.platformDispatcher.localeTestValue = const Locale('ko', 'KR');
        tester.platformDispatcher.localesTestValue = const [Locale('ko', 'KR')];
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        final tempDir = Directory.systemTemp.createTempSync('gc_l10n_ko_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final store = _InMemoryAppStateStore(
          initialTasks: [],
          downloadDir: tempDir.path,
        );
        expect(store.currentSettings.languageCode, isNull);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(
                () => _FixedUiStyleNotifier(UiStyle.macos),
              ),
              appStateStoreProvider.overrideWithValue(store),
              dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('검색'), findsOneWidget);
        expect(find.text('설정'), findsOneWidget);
        expect(find.text('Search'), findsNothing);
      },
    );

    testWidgets(
      'first launch falls back to English for unsupported OS locale',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        tester.platformDispatcher.localeTestValue = const Locale('nl', 'NL');
        tester.platformDispatcher.localesTestValue = const [Locale('nl', 'NL')];
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        final tempDir = Directory.systemTemp.createTempSync('gc_l10n_nl_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final store = _InMemoryAppStateStore(
          initialTasks: [],
          downloadDir: tempDir.path,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(
                () => _FixedUiStyleNotifier(UiStyle.macos),
              ),
              appStateStoreProvider.overrideWithValue(store),
              dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Search'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('검색'), findsNothing);
      },
    );

    testWidgets(
      'changing language in Settings updates UI immediately and persists setting',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1360, 860));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
        tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        final tempDir = Directory.systemTemp.createTempSync('gc_l10n_switch_');
        addTearDown(() => tempDir.deleteSync(recursive: true));

        final store = _InMemoryAppStateStore(
          initialTasks: [],
          downloadDir: tempDir.path,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              uiStyleProvider.overrideWith(
                () => _FixedUiStyleNotifier(UiStyle.macos),
              ),
              appStateStoreProvider.overrideWithValue(store),
              dataSourceProvider.overrideWithValue(_FakeDataSource(const [])),
            ],
            child: const GetComicsApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to Settings tab.
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('App Language'), findsOneWidget);

        // Switch to Korean.
        await tester.tap(find.byKey(const ValueKey('language_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('한국어').last);
        await tester.pumpAndSettle();

        expect(store.currentSettings.languageCode, 'ko');
        expect(find.text('언어'), findsOneWidget);
        expect(find.text('앱 언어'), findsOneWidget);
        expect(find.text('설정'), findsOneWidget);

        // Switch explicitly to English.
        await tester.tap(find.byKey(const ValueKey('language_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('English').last);
        await tester.pumpAndSettle();

        expect(store.currentSettings.languageCode, 'en');
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);

        // Switch back to System Default (clears override).
        await tester.tap(find.byKey(const ValueKey('language_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('System Default').last);
        await tester.pumpAndSettle();

        expect(store.currentSettings.languageCode, isNull);
        expect(find.text('Language'), findsOneWidget);
      },
    );

    test('appLocaleListResolutionCallback resolves all 13 locales and fallback', () {
      const supported = AppLocalizations.supportedLocales;

      expect(
        appLocaleListResolutionCallback(const [Locale('en', 'US')], supported),
        const Locale('en'),
      );
      expect(
        appLocaleListResolutionCallback(const [Locale('zh', 'CN')], supported),
        const Locale('zh'),
      );
      expect(
        appLocaleListResolutionCallback(const [Locale('zh', 'TW')], supported),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        appLocaleListResolutionCallback(const [Locale('zh', 'HK')], supported),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        appLocaleListResolutionCallback(
          const [Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')],
          supported,
        ),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        appLocaleListResolutionCallback(const [Locale('pt', 'BR')], supported),
        const Locale('pt'),
      );
      for (final code in const ['ja', 'ko', 'es', 'fr', 'de', 'ru', 'it', 'pl', 'tr']) {
        expect(
          appLocaleListResolutionCallback([Locale(code)], supported),
          Locale(code),
        );
      }
      expect(
        appLocaleListResolutionCallback(
          const [Locale('nl', 'NL'), Locale('sv', 'SE')],
          supported,
        ),
        const Locale('en'),
      );
    });

    for (final option in AppLanguageOption.values.where(
      (o) => o != AppLanguageOption.system,
    )) {
      testWidgets(
        'renders full app cleanly in ${option.name} without overflow or errors',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(1360, 860));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          final tempDir =
              Directory.systemTemp.createTempSync('gc_l10n_${option.name}_');
          addTearDown(() => tempDir.deleteSync(recursive: true));

          final now = DateTime(2026, 12, 3, 6, 0);
          final post = ComicPost(
            id: 3001,
            title: 'Batman Pack #1',
            slug: 'batman-pack-1',
            url: 'https://getcomics.org/dc/batman-pack-1/',
            publishedAt: now,
            description: '',
            year: '2026',
            sizeLabel: '120 MB',
            categories: const [],
            items: const [
              DownloadItem(
                itemKey: '3001_0',
                postId: 3001,
                postTitle: 'Batman Pack #1',
                label: 'Batman #1.cbz',
                sizeLabel: '120 MB',
                mirrors: [
                  MirrorLink(
                    label: 'DOWNLOAD NOW',
                    rawUrl: 'https://getcomics.org/dls/b1',
                    host: MirrorHost.mainServer,
                    support: MirrorSupport.supported,
                    defaultPriority: 0,
                  ),
                ],
              ),
            ],
          );

          final store = _InMemoryAppStateStore(
            initialTasks: [
              DownloadTask(
                id: 't_l10n',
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
            ],
            downloadDir: tempDir.path,
            initialLanguageCode: option.languageCode,
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                uiStyleProvider.overrideWith(
                  () => _FixedUiStyleNotifier(UiStyle.macos),
                ),
                appStateStoreProvider.overrideWithValue(store),
                dataSourceProvider.overrideWithValue(_FakeDataSource([post])),
              ],
              child: const GetComicsApp(),
            ),
          );
          await tester.pumpAndSettle();

          final expectedL10n = lookupAppLocalizations(
            resolveOverrideLocale(option.languageCode)!,
          );
          expect(find.text(expectedL10n.searchButton), findsAtLeastNWidgets(1));
          expect(find.text(expectedL10n.navSettings), findsOneWidget);

          // Trigger a search to also render post cards & result action bar.
          await tester.enterText(find.byType(EditableText).first, 'batman');
          await tester.tap(find.text(expectedL10n.searchButton).last);
          await tester.pumpAndSettle();
          expect(find.text('Batman Pack #1'), findsOneWidget);

          // Visit Settings page as well to ensure all controls render cleanly.
          await tester.tap(find.text(expectedL10n.navSettings));
          await tester.pumpAndSettle();
          expect(
            find.text(expectedL10n.settingsLanguageSection),
            findsOneWidget,
          );
        },
      );
    }
  });
}
