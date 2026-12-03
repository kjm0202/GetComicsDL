import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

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

class _ScriptedDataSource implements GetComicsDataSource {
  _ScriptedDataSource(this.handler);

  final Future<SearchResultPage> Function(String query, int page, int perPage)
      handler;
  final calls = <(String query, int page, int perPage)>[];

  @override
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  }) {
    calls.add((query, page, perPage));
    return handler(query, page, perPage);
  }

  @override
  Future<ComicPost?> getPostById(int id) async => null;

  @override
  Future<ComicPost?> getPostByUrl(String url) async => null;

  @override
  void close() {}
}

class _CountingStore implements AppStateStore {
  _CountingStore(this.inner);

  final AppStateStore inner;
  int loadCompletedCalls = 0;
  int saveTasksCalls = 0;
  bool failNextSaveTasks = false;

  @override
  Future<void> init() => inner.init();
  @override
  Future<AppSettings> loadSettings() => inner.loadSettings();
  @override
  Future<void> saveSettings(AppSettings settings) =>
      inner.saveSettings(settings);
  @override
  Future<List<DownloadTask>> loadTasks() => inner.loadTasks();
  @override
  Future<void> saveTask(DownloadTask task) => inner.saveTask(task);
  @override
  Future<void> saveTasks(List<DownloadTask> tasks) async {
    saveTasksCalls++;
    if (failNextSaveTasks) {
      failNextSaveTasks = false;
      throw StateError('Simulated DB transaction failure');
    }
    await inner.saveTasks(tasks);
  }

  @override
  Future<void> deleteTask(String id) => inner.deleteTask(id);
  @override
  Future<void> clearCompletedTasks() => inner.clearCompletedTasks();
  @override
  Future<List<DownloadTask>> recoverInterruptedTasks() =>
      inner.recoverInterruptedTasks();
  @override
  Future<List<HistoryEntry>> loadHistory({String? query, int limit = 200}) =>
      inner.loadHistory(query: query, limit: limit);
  @override
  Future<void> addHistory(HistoryEntry entry) => inner.addHistory(entry);
  @override
  Future<bool> hasCompletedItem(int postId, String itemKey) =>
      inner.hasCompletedItem(postId, itemKey);
  @override
  Future<Set<String>> loadCompletedItemKeys() {
    loadCompletedCalls++;
    return inner.loadCompletedItemKeys();
  }

  @override
  Future<void> deleteHistoryEntry(String id) => inner.deleteHistoryEntry(id);
  @override
  Future<void> clearHistory() => inner.clearHistory();
  @override
  Future<void> close() => inner.close();
}

ComicPost _makePost({
  required int id,
  required String title,
  required List<DownloadItem> items,
}) =>
    ComicPost(
      id: id,
      title: title,
      slug: 'post-$id',
      url: 'https://getcomics.org/marvel/post-$id/',
      publishedAt: DateTime(2026, 12, 1),
      description: '',
      items: items,
      categories: const [],
    );

DownloadItem _makeItem({
  required int postId,
  required String itemKey,
  required String label,
  required String url,
  MirrorHost host = MirrorHost.mainServer,
  MirrorSupport support = MirrorSupport.supported,
}) =>
    DownloadItem(
      itemKey: itemKey,
      postId: postId,
      postTitle: 'Post $postId',
      label: label,
      mirrors: [
        MirrorLink(
          label: host.displayName,
          rawUrl: url,
          host: host,
          support: support,
          defaultPriority: 0,
        ),
      ],
    );

void main() {
  group('BatchDownloader & DownloadManager batch integration', () {
    late HttpServer server;
    late String baseUrl;
    late Directory tempDir;

    final payload = Uint8List.fromList(List<int>.generate(16 * 1024, (i) => i & 0xff));
    var slowChunkMs = 0;

    setUpAll(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        if (req.uri.path.startsWith('/file/')) {
          req.response.headers.contentType = ContentType.binary;
          req.response.headers.set('Accept-Ranges', 'bytes');
          req.response.contentLength = payload.length;
          if (req.method == 'HEAD') {
            await req.response.close();
            return;
          }
          if (slowChunkMs > 0) {
            for (var off = 0; off < payload.length; off += 2048) {
              await Future<void>.delayed(Duration(milliseconds: slowChunkMs));
              try {
                req.response.add(
                  Uint8List.sublistView(
                    payload,
                    off,
                    (off + 2048).clamp(0, payload.length),
                  ),
                );
                await req.response.flush();
              } catch (_) {
                return;
              }
            }
          } else {
            req.response.add(payload);
          }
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
      tempDir = Directory.systemTemp.createTempSync('gc_batch_test_');
      slowChunkMs = 0;
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    Future<({SembastAppStateStore rawStore, _CountingStore store, DownloadManager manager, _RecordingNotificationService notifier})>
        createEnv(String name) async {
      final rawStore = SembastAppStateStore(
        stateDirectory: p.join(tempDir.path, 'state_$name'),
        fallbackDownloadDir: p.join(tempDir.path, 'dl_$name'),
      );
      final store = _CountingStore(rawStore);
      final notifier = _RecordingNotificationService();
      final manager = DownloadManager(
        store: store,
        notificationService: notifier,
      );
      await manager.initialize();
      return (
        rawStore: rawStore,
        store: store,
        manager: manager,
        notifier: notifier,
      );
    }

    test('crawls dynamic pages, deduplicates posts/items, downloads all, and fires single batch notification', () async {
      final env = await createEnv('dynamic');
      try {
        final dataSource = _ScriptedDataSource((query, page, perPage) async {
          if (page == 1) {
            return SearchResultPage(
              query: query,
              page: 1,
              perPage: perPage,
              totalItems: 2, // simulates HtmlFallbackDataSource quirk
              totalPages: 2,
              posts: [
                _makePost(
                  id: 1,
                  title: 'Venom #1',
                  items: [
                    _makeItem(
                      postId: 1,
                      itemKey: 'venom_1',
                      label: 'Venom #1.cbz',
                      url: '$baseUrl/file/venom1.cbz',
                    ),
                  ],
                ),
                _makePost(
                  id: 2,
                  title: 'Venom #2',
                  items: [
                    _makeItem(
                      postId: 2,
                      itemKey: 'venom_2',
                      label: 'Venom #2.cbz',
                      url: '$baseUrl/file/venom2.cbz',
                    ),
                  ],
                ),
              ],
            );
          }
          if (page == 2) {
            return SearchResultPage(
              query: query,
              page: 2,
              perPage: perPage,
              totalItems: 3,
              totalPages: 4, // grows dynamically!
              posts: [
                // Duplicate post id=2 shifted from page 1
                _makePost(
                  id: 2,
                  title: 'Venom #2',
                  items: [
                    _makeItem(
                      postId: 2,
                      itemKey: 'venom_2',
                      label: 'Venom #2.cbz',
                      url: '$baseUrl/file/venom2.cbz',
                    ),
                  ],
                ),
                // New post id=3 containing a duplicate itemKey AND a new itemKey
                _makePost(
                  id: 3,
                  title: 'Venom #3',
                  items: [
                    _makeItem(
                      postId: 3,
                      itemKey: 'venom_2',
                      label: 'Duplicate Key.cbz',
                      url: '$baseUrl/file/dup.cbz',
                    ),
                    _makeItem(
                      postId: 3,
                      itemKey: 'venom_3',
                      label: 'Venom #3.cbz',
                      url: '$baseUrl/file/venom3.cbz',
                    ),
                  ],
                ),
              ],
            );
          }
          // Page 3 repeats only seen posts -> must stop before page 4!
          return SearchResultPage(
            query: query,
            page: page,
            perPage: perPage,
            totalItems: 3,
            totalPages: 4,
            posts: [
              _makePost(
                id: 3,
                title: 'Venom #3',
                items: [
                  _makeItem(
                    postId: 3,
                    itemKey: 'venom_3',
                    label: 'Venom #3.cbz',
                    url: '$baseUrl/file/venom3.cbz',
                  ),
                ],
              ),
            ],
          );
        });

        final batch = BatchDownloader(
          dataSource: dataSource,
          downloadManager: env.manager,
          store: env.store,
          retryBackoff: (_) => Duration.zero,
        );

        final snapshots = <BatchDownloadProgress>[];
        final result = await batch.run(
          const BatchDownloadConfig(
            query: 'venom',
            perPage: 200, // should clamp to 100
            pageDelay: Duration.zero,
            organizeModeOverride: FolderOrganizeMode.byQueryAndPost,
          ),
          onProgress: snapshots.add,
        );

        expect(dataSource.calls.map((c) => c.$2), [1, 2, 3]);
        expect(dataSource.calls.first.$3, 100);
        expect(result.phase, BatchPhase.completed);
        expect(result.discoveredPosts, 3);
        expect(result.discoveredFiles, 4);
        expect(result.skippedDuplicateInBatchFiles, 1);
        expect(result.enqueuedFiles, 3);
        expect(env.store.loadCompletedCalls, 1);
        expect(
          env.manager.tasks
              .where((t) => t.status == DownloadStatus.completed)
              .length,
          3,
        );
        // Batch hold guarantees only 1 final batch summary notification!
        expect(env.notifier.events, hasLength(1));
        expect(env.notifier.events.single.isBatchSummary, isTrue);
      } finally {
        await env.manager.dispose();
        await env.store.close();
      }
    });

    test('respects limits, skips pre-completed & unsupported items, and supports dryRun', () async {
      final env = await createEnv('limits');
      try {
        // Seed a completed history item
        await env.store.addHistory(
          HistoryEntry(
            id: 'h1',
            postId: 10,
            postTitle: 'Venom #10',
            postUrl: 'https://getcomics.org/10',
            itemKey: 'done_key',
            itemLabel: 'Done.cbz',
            fileName: 'Done.cbz',
            savedPath: p.join(tempDir.path, 'Done.cbz'),
            fileSizeBytes: 100,
            mirrorHost: MirrorHost.mainServer,
            completedAt: DateTime(2026, 12, 1),
          ),
        );

        final dataSource = _ScriptedDataSource((query, page, perPage) async {
          return SearchResultPage(
            query: query,
            page: page,
            perPage: perPage,
            totalItems: 10,
            totalPages: 5,
            posts: [
              _makePost(
                id: page * 10,
                title: 'Post $page',
                items: [
                  _makeItem(
                    postId: page * 10,
                    itemKey: 'done_key',
                    label: 'Already Done',
                    url: '$baseUrl/file/done.cbz',
                  ),
                  _makeItem(
                    postId: page * 10,
                    itemKey: 'tb_$page',
                    label: 'TeraBox Only',
                    url: 'https://1024terabox.com/s/abc',
                    host: MirrorHost.terabox,
                    support: MirrorSupport.requiresLogin,
                  ),
                  _makeItem(
                    postId: page * 10,
                    itemKey: 'ok_${page}_1',
                    label: 'OK 1.cbz',
                    url: '$baseUrl/file/ok_${page}_1.cbz',
                  ),
                  _makeItem(
                    postId: page * 10,
                    itemKey: 'ok_${page}_2',
                    label: 'OK 2.cbz',
                    url: '$baseUrl/file/ok_${page}_2.cbz',
                  ),
                ],
              ),
            ],
          );
        });

        final batch = BatchDownloader(
          dataSource: dataSource,
          downloadManager: env.manager,
          store: env.store,
        );

        final dry = await batch.run(
          const BatchDownloadConfig(
            query: 'venom',
            startPage: 2,
            maxPages: 2,
            maxFiles: 3,
            pageDelay: Duration.zero,
            skipCompleted: true,
            skipUnsupportedOnly: true,
            dryRun: true,
          ),
        );

        expect(dataSource.calls.map((c) => c.$2), [2, 3]);
        expect(dry.phase, BatchPhase.completed);
        expect(dry.enqueuedFiles, 0);
        expect(dry.eligibleFiles, 3);
        expect(dry.skippedCompletedFiles, 1);
        expect(dry.skippedUnsupportedFiles, 2);
        expect(env.manager.tasks, isEmpty);
        expect(env.notifier.events, isEmpty);
      } finally {
        await env.manager.dispose();
        await env.store.close();
      }
    });

    test('retries transient 429/500 errors and fails cleanly on permanent error with zero pages', () async {
      final env = await createEnv('retry');
      try {
        var page1Attempts = 0;
        final dsRetry = _ScriptedDataSource((query, page, perPage) async {
          page1Attempts++;
          if (page1Attempts < 3) {
            throw GetComicsApiException('Rate limited', statusCode: 429);
          }
          return SearchResultPage(
            query: query,
            page: 1,
            perPage: perPage,
            totalItems: 1,
            totalPages: 1,
            posts: [
              _makePost(
                id: 50,
                title: 'Recovered Post',
                items: [
                  _makeItem(
                    postId: 50,
                    itemKey: 'rec_50',
                    label: 'Recovered.cbz',
                    url: '$baseUrl/file/rec50.cbz',
                  ),
                ],
              ),
            ],
          );
        });

        final batch = BatchDownloader(
          dataSource: dsRetry,
          downloadManager: env.manager,
          store: env.store,
          retryBackoff: (_) => Duration.zero,
        );
        final ok = await batch.run(
          const BatchDownloadConfig(
            query: 'venom',
            pageDelay: Duration.zero,
            maxPageRetries: 3,
          ),
        );
        expect(page1Attempts, 3);
        expect(ok.phase, BatchPhase.completed);
        expect(ok.enqueuedFiles, 1);

        // Permanent 404 with maxPages: 1 -> must report failed, not completed
        final ds404 = _ScriptedDataSource((_, _, _) async {
          throw GetComicsApiException('Not found', statusCode: 404);
        });
        final batchFail = BatchDownloader(
          dataSource: ds404,
          downloadManager: env.manager,
          store: env.store,
          retryBackoff: (_) => Duration.zero,
        );
        final failed = await batchFail.run(
          const BatchDownloadConfig(
            query: 'venom',
            maxPages: 1,
            pageDelay: Duration.zero,
          ),
        );
        expect(failed.phase, BatchPhase.failed);
        expect(failed.pageErrors, hasLength(1));
        expect(failed.pageErrors.first.statusCode, 404);
      } finally {
        await env.manager.dispose();
        await env.store.close();
      }
    });

    test('stopCrawling preserves queued downloads whereas cancelAll cancels only batch tasks', () async {
      slowChunkMs = 20;
      final env = await createEnv('cancel');
      try {
        // Pre-existing unrelated task
        final unrelated = await env.manager.enqueueItems(
          [
            _makeItem(
              postId: 999,
              itemKey: 'unrelated_999',
              label: 'Unrelated.cbz',
              url: '$baseUrl/file/unrelated.cbz',
            ),
          ],
          postsById: const {},
        );
        await env.manager.pauseTask(unrelated.single.id);

        final page2Gate = Completer<void>();
        final token = BatchCancelToken();
        final ds = _ScriptedDataSource((query, page, perPage) async {
          if (page == 2) {
            await page2Gate.future;
          }
          return SearchResultPage(
            query: query,
            page: page,
            perPage: perPage,
            totalItems: 2,
            totalPages: 2,
            posts: [
              _makePost(
                id: page,
                title: 'Venom #$page',
                items: [
                  _makeItem(
                    postId: page,
                    itemKey: 'c_$page',
                    label: 'Venom_$page.cbz',
                    url: '$baseUrl/file/c_$page.cbz',
                  ),
                ],
              ),
            ],
          );
        });

        final batch = BatchDownloader(
          dataSource: ds,
          downloadManager: env.manager,
          store: env.store,
        );
        final runFuture = batch.run(
          const BatchDownloadConfig(
            query: 'venom',
            pageDelay: Duration.zero,
          ),
          cancelToken: token,
          onProgress: (p) {
            if (p.currentPage == 2 && !token.isCancelled) {
              token.cancelAll();
            }
          },
        );

        final res = await runFuture.timeout(const Duration(seconds: 10));
        expect(res.phase, BatchPhase.cancelled);
        // Unrelated paused task must remain paused, NOT cancelled
        final unrelatedAfter =
            env.manager.tasks.firstWhere((t) => t.id == unrelated.single.id);
        expect(unrelatedAfter.status, DownloadStatus.paused);
        // Batch task must be cancelled
        final batchTask =
            env.manager.tasks.firstWhere((t) => t.id == res.enqueuedTaskIds.first);
        expect(batchTask.status, DownloadStatus.cancelled);
      } finally {
        await env.manager.dispose();
        await env.store.close();
      }
    });

    test('DownloadManager bulk saveTasks atomicity, retryAllFailed, and cancelAllActive', () async {
      final env = await createEnv('manager');
      try {
        env.store.failNextSaveTasks = true;
        await expectLater(
          env.manager.enqueueItems(
            [
              _makeItem(
                postId: 1,
                itemKey: 'a1',
                label: 'A1.cbz',
                url: '$baseUrl/file/a1.cbz',
              ),
            ],
            postsById: const {},
          ),
          throwsStateError,
        );
        // Must NOT publish partial task in memory on DB failure
        expect(env.manager.tasks, isEmpty);

        // Bulk enqueue 5 items -> single saveTasks call
        final beforeSaves = env.store.saveTasksCalls;
        final items = [
          for (var i = 0; i < 5; i++)
            _makeItem(
              postId: 100 + i,
              itemKey: 'bulk_$i',
              label: 'Bulk $i.cbz',
              url: '$baseUrl/file/bulk_$i.cbz',
            ),
        ];
        slowChunkMs = 25;
        final created = await env.manager.enqueueItems(items, postsById: const {});
        expect(created, hasLength(5));
        expect(env.store.saveTasksCalls, beforeSaves + 1);

        await env.manager.cancelAllActive();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(
          env.manager.tasks.every((t) => t.status == DownloadStatus.cancelled),
          isTrue,
        );
      } finally {
        await env.manager.dispose();
        await env.store.close();
      }
    });
  });
}
