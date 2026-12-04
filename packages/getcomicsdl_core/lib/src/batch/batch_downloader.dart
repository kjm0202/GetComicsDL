import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import '../api/getcomics_data_source.dart';
import '../download/download_manager.dart';
import '../models/app_settings.dart';
import '../models/comic_post.dart';
import '../models/download_item.dart';
import '../models/download_task.dart';
import '../storage/app_state_store.dart';

/// Lifecycle phase of a multi-page batch download run.
enum BatchPhase {
  idle,
  crawling,
  draining,
  completed,
  cancelled,
  failed,
}

/// Record of a search page that permanently failed after retries.
class BatchPageError {
  const BatchPageError({
    required this.page,
    required this.message,
    this.statusCode,
    required this.timestamp,
  });

  final int page;
  final String message;
  final int? statusCode;
  final DateTime timestamp;
}

/// Configuration for a multi-page batch search and download operation.
class BatchDownloadConfig {
  const BatchDownloadConfig({
    required this.query,
    this.startPage = 1,
    this.maxPages,
    this.maxPosts,
    this.maxFiles,
    this.perPage = 20,
    this.pageDelay = const Duration(milliseconds: 500),
    this.maxPageRetries = 3,
    this.skipCompleted = true,
    this.skipUnsupportedOnly = false,
    this.dryRun = false,
    this.stopOnPageError = false,
    this.organizeModeOverride,
    this.downloadDirectoryOverride,
    this.duplicatePolicyOverride,
  });

  final String query;
  final int startPage;
  final int? maxPages;
  final int? maxPosts;
  final int? maxFiles;
  final int perPage;
  final Duration pageDelay;
  final int maxPageRetries;
  final bool skipCompleted;
  final bool skipUnsupportedOnly;
  final bool dryRun;
  final bool stopOnPageError;
  final FolderOrganizeMode? organizeModeOverride;
  final String? downloadDirectoryOverride;
  final DuplicatePolicy? duplicatePolicyOverride;

  void validate() {
    if (query.trim().isEmpty) {
      throw ArgumentError.value(query, 'query', '검색어가 비어 있습니다.');
    }
    if (startPage < 1) {
      throw ArgumentError.value(startPage, 'startPage', '시작 페이지는 1 이상이어야 합니다.');
    }
    for (final entry in <String, int?>{
      'maxPages': maxPages,
      'maxPosts': maxPosts,
      'maxFiles': maxFiles,
      'maxPageRetries': maxPageRetries,
    }.entries) {
      final value = entry.value;
      if (value != null && value < 0) {
        throw ArgumentError.value(value, entry.key, '0 이상의 값이어야 합니다.');
      }
    }
    if (pageDelay.isNegative) {
      throw ArgumentError.value(pageDelay, 'pageDelay', '0 이상이어야 합니다.');
    }
  }
}

/// Immutable snapshot of a batch download run's progress.
class BatchDownloadProgress {
  BatchDownloadProgress({
    required this.query,
    this.phase = BatchPhase.idle,
    this.currentPage = 0,
    this.pagesFetched = 0,
    this.totalPages,
    this.estimatedTotalPosts,
    this.discoveredPosts = 0,
    this.discoveredFiles = 0,
    this.enqueuedFiles = 0,
    this.skippedCompletedFiles = 0,
    this.skippedUnsupportedFiles = 0,
    this.skippedDuplicateInBatchFiles = 0,
    Iterable<String> enqueuedTaskIds = const [],
    Iterable<BatchPageError> pageErrors = const [],
    this.statusMessage,
    this.crawlStoppedEarly = false,
    DateTime? startedAt,
    this.crawlFinishedAt,
    this.finishedAt,
    this.startPage = 1,
    this.maxPages,
    this.pagesAttempted = 0,
  })  : startedAt = startedAt ?? DateTime.now(),
        enqueuedTaskIds = List<String>.unmodifiable(enqueuedTaskIds),
        pageErrors = List<BatchPageError>.unmodifiable(pageErrors);

  final String query;
  final BatchPhase phase;
  final int currentPage;
  final int pagesFetched;
  final int? totalPages;
  final int? estimatedTotalPosts;
  final int discoveredPosts;
  final int discoveredFiles;
  final int enqueuedFiles;
  final int skippedCompletedFiles;
  final int skippedUnsupportedFiles;
  final int skippedDuplicateInBatchFiles;
  final List<String> enqueuedTaskIds;
  final List<BatchPageError> pageErrors;
  final String? statusMessage;
  final bool crawlStoppedEarly;
  final DateTime startedAt;
  final DateTime? crawlFinishedAt;
  final DateTime? finishedAt;
  final int startPage;
  final int? maxPages;
  final int pagesAttempted;

  bool get isRunning =>
      phase == BatchPhase.crawling || phase == BatchPhase.draining;
  bool get isCrawling => phase == BatchPhase.crawling;

  /// Number of candidate files eligible to be queued (useful in dry-run mode).
  int get eligibleFiles =>
      discoveredFiles -
      skippedCompletedFiles -
      skippedUnsupportedFiles -
      skippedDuplicateInBatchFiles;

  /// Fractional crawl progress in `0.0..1.0`, or `null` if total pages is not yet known.
  double? get crawlProgress {
    if (crawlFinishedAt != null && !crawlStoppedEarly) return 1.0;
    final known = totalPages;
    final remaining = known == null ? null : math.max(0, known - startPage + 1);
    final cap = maxPages;
    final target = remaining == null
        ? cap
        : cap == null
            ? remaining
            : math.min(remaining, cap);
    if (target == null || target <= 0) return null;
    return (pagesAttempted / target).clamp(0.0, 1.0).toDouble();
  }
}

/// Cancellation handle supporting crawl-only stop vs full batch cancellation.
class BatchCancelToken {
  bool _stopped = false;
  bool _cancelled = false;
  final _stopListeners = <void Function()>{};
  final _cancelListeners = <void Function()>{};

  bool get isCrawlStopped => _stopped;
  bool get isCancelled => _cancelled;

  /// Stops fetching further search pages while letting already-enqueued tasks continue.
  void stopCrawling() {
    if (_stopped) return;
    _stopped = true;
    final listeners = _stopListeners.toList();
    _stopListeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  /// Stops crawling AND cancels all tasks enqueued by this batch run.
  void cancelAll() {
    if (_cancelled) return;
    _cancelled = true;
    stopCrawling();
    final listeners = _cancelListeners.toList();
    _cancelListeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  void _onStop(void Function() listener) {
    if (_stopped) {
      listener();
    } else {
      _stopListeners.add(listener);
    }
  }

  void _onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _cancelListeners.add(listener);
    }
  }

  void _offStop(void Function() listener) => _stopListeners.remove(listener);
  void _offCancel(void Function() listener) => _cancelListeners.remove(listener);
}

class _BatchState {
  _BatchState(this.config)
      : query = config.query.trim(),
        currentPage = config.startPage,
        startedAt = DateTime.now();

  final BatchDownloadConfig config;
  final String query;
  final DateTime startedAt;
  BatchPhase phase = BatchPhase.crawling;
  int currentPage;
  int pagesAttempted = 0;
  int pagesFetched = 0;
  int? totalPages;
  int? estimatedTotalPosts;
  int observedPageSize = 0;
  int discoveredPosts = 0;
  int discoveredFiles = 0;
  int skippedCompletedFiles = 0;
  int skippedUnsupportedFiles = 0;
  int skippedDuplicateInBatchFiles = 0;
  final enqueuedTaskIds = <String>{};
  final pageErrors = <BatchPageError>[];
  String? statusMessage;
  String? crawlFailure;
  bool crawlStoppedEarly = false;
  DateTime? crawlFinishedAt;
  DateTime? finishedAt;

  int get eligibleFiles =>
      discoveredFiles -
      skippedCompletedFiles -
      skippedUnsupportedFiles -
      skippedDuplicateInBatchFiles;

  BatchDownloadProgress snapshot() => BatchDownloadProgress(
        query: query,
        phase: phase,
        currentPage: currentPage,
        pagesFetched: pagesFetched,
        totalPages: totalPages,
        estimatedTotalPosts: estimatedTotalPosts,
        discoveredPosts: discoveredPosts,
        discoveredFiles: discoveredFiles,
        enqueuedFiles: enqueuedTaskIds.length,
        skippedCompletedFiles: skippedCompletedFiles,
        skippedUnsupportedFiles: skippedUnsupportedFiles,
        skippedDuplicateInBatchFiles: skippedDuplicateInBatchFiles,
        enqueuedTaskIds: enqueuedTaskIds,
        pageErrors: pageErrors,
        statusMessage: statusMessage,
        crawlStoppedEarly: crawlStoppedEarly,
        startedAt: startedAt,
        crawlFinishedAt: crawlFinishedAt,
        finishedAt: finishedAt,
        startPage: config.startPage,
        maxPages: config.maxPages,
        pagesAttempted: pagesAttempted,
      );
}

/// Crawls all search result pages for a keyword and streams downloadable items
/// into [DownloadManager] with deduplication, retry backoff, and cancellation.
class BatchDownloader {
  BatchDownloader({
    required this.dataSource,
    required this.downloadManager,
    required this.store,
    Duration Function(int retryAttempt)? retryBackoff,
  }) : _retryBackoff = retryBackoff ?? _defaultRetryBackoff;

  final GetComicsDataSource dataSource;
  final DownloadManager downloadManager;
  final AppStateStore store;
  final Duration Function(int retryAttempt) _retryBackoff;

  static Duration _defaultRetryBackoff(int retryAttempt) =>
      Duration(seconds: 1 << math.min(retryAttempt, 5));

  Future<BatchDownloadProgress> run(
    BatchDownloadConfig config, {
    BatchCancelToken? cancelToken,
    void Function(BatchDownloadProgress progress)? onProgress,
    bool waitForDownloads = true,
  }) async {
    config.validate();
    final token = cancelToken ?? BatchCancelToken();
    final state = _BatchState(config);
    var batchOpened = false;

    void emit(String message) {
      state.statusMessage = message;
      onProgress?.call(state.snapshot());
    }

    final msg = downloadManager.messages;
    try {
      emit(msg.batchPreparing);
      if (!token.isCrawlStopped) {
        final policy = config.duplicatePolicyOverride ??
            downloadManager.settings.duplicatePolicy;
        final completedKeys = config.skipCompleted &&
                policy == DuplicatePolicy.skip
            ? (await store.loadCompletedItemKeys()).toSet()
            : <String>{};

        if (!token.isCrawlStopped && !config.dryRun) {
          downloadManager.beginBatch();
          batchOpened = true;
        }

        state.crawlStoppedEarly =
            !await _crawl(state, token, completedKeys, policy, emit);
      } else {
        state.crawlStoppedEarly = true;
      }

      state.crawlFinishedAt = DateTime.now();
      if (!token.isCrawlStopped &&
          state.pagesFetched == 0 &&
          state.pageErrors.isNotEmpty) {
        state.crawlFailure ??= msg.batchNoPagesFetched;
      }

      if (!token.isCancelled &&
          !config.dryRun &&
          waitForDownloads &&
          state.enqueuedTaskIds.isNotEmpty) {
        state.phase = BatchPhase.draining;
        emit(msg.batchWaitingDownloads);
        await _drain(state, token, emit);
      }

      if (state.crawlFailure case final failure?) {
        state.phase = BatchPhase.failed;
        state.statusMessage = failure;
      } else {
        state.phase = BatchPhase.completed;
        state.statusMessage = config.dryRun
            ? msg.batchDryRunEstimate(state.eligibleFiles)
            : state.crawlStoppedEarly
                ? msg.batchCrawlStopped(state.enqueuedTaskIds.length)
                : state.pageErrors.isEmpty
                    ? msg.batchCompleted
                    : msg.batchCompletedWithPageErrors;
      }
    } catch (error) {
      state.crawlStoppedEarly =
          state.crawlFinishedAt == null || state.crawlStoppedEarly;
      state.phase = BatchPhase.failed;
      state.statusMessage = msg.batchFailed(error);
    } finally {
      if (token.isCancelled) {
        try {
          if (!config.dryRun && state.enqueuedTaskIds.isNotEmpty) {
            await downloadManager.cancelTasks(state.enqueuedTaskIds);
          }
          state.phase = BatchPhase.cancelled;
          state.statusMessage = msg.batchCancelled;
        } catch (error) {
          state.phase = BatchPhase.failed;
          state.statusMessage = msg.batchCancelFailed(error);
        }
      }
      if (batchOpened) {
        try {
          downloadManager.endBatch();
        } catch (error) {
          state.phase = BatchPhase.failed;
          state.statusMessage = msg.batchEndFailed(error);
        }
      }
      state.crawlFinishedAt ??= DateTime.now();
      state.finishedAt = DateTime.now();
    }

    final progress = state.snapshot();
    onProgress?.call(progress);
    return progress;
  }

  bool _limitReached(int? max, int count) => max != null && count >= max;

  bool _limitsReached(_BatchState s) =>
      _limitReached(s.config.maxPages, s.pagesAttempted) ||
      _limitReached(s.config.maxPosts, s.discoveredPosts) ||
      _limitReached(s.config.maxFiles, s.eligibleFiles);

  Future<bool> _crawl(
    _BatchState s,
    BatchCancelToken token,
    Set<String> completedKeys,
    DuplicatePolicy policy,
    void Function(String) emit,
  ) async {
    final msg = downloadManager.messages;
    final config = s.config;
    final perPage = config.perPage.clamp(1, 100);
    final seenPosts = <int>{};
    final seenItems = <String>{};
    var page = config.startPage;
    var consecutiveErrors = 0;

    while (!token.isCrawlStopped) {
      final total = s.totalPages;
      if (total != null && page > total) return true;
      if (_limitsReached(s)) return false;

      s.currentPage = page;
      s.pagesAttempted++;
      emit(msg.batchCrawlingPage(page));

      SearchResultPage? result;
      try {
        result = await _fetch(s.query, page, perPage, config, token);
      } catch (error) {
        if (token.isCrawlStopped) return false;
        final status = error is GetComicsApiException ? error.statusCode : null;
        s.pageErrors.add(
          BatchPageError(
            page: page,
            message: error.toString(),
            statusCode: status,
            timestamp: DateTime.now(),
          ),
        );
        consecutiveErrors++;
        emit(msg.batchPageFailed(page));
        if (config.stopOnPageError || consecutiveErrors >= 3) {
          s.crawlFailure = msg.batchPageFailedAbort(page);
          return false;
        }
        page++;
        if ((s.totalPages == null || page <= s.totalPages!) &&
            !_limitsReached(s)) {
          await _delay(config.pageDelay, token);
        }
        continue;
      }

      if (result == null || token.isCrawlStopped) return false;
      consecutiveErrors = 0;
      s.pagesFetched++;

      var reportedPages = math.max(0, result.totalPages);
      if (result.posts.isNotEmpty) {
        reportedPages = math.max(reportedPages, page);
      }
      if (result.hasNextPage) {
        reportedPages = math.max(reportedPages, page + 1);
      }
      s.totalPages = math.max(s.totalPages ?? 0, reportedPages);
      s.observedPageSize = math.max(s.observedPageSize, result.posts.length);
      final estimated = result.totalItems <= result.posts.length &&
              s.totalPages! > 1
          ? math.max(result.totalItems, s.totalPages! * s.observedPageSize)
          : result.totalItems;
      s.estimatedTotalPosts = math.max(s.estimatedTotalPosts ?? 0, estimated);
      if (result.posts.isEmpty) {
        emit(msg.batchPageNoResults(page));
        return true;
      }

      final items = <DownloadItem>[];
      final postsById = <int, ComicPost>{};
      var newPostCount = 0;
      var truncated = false;

      for (final post in result.posts) {
        if (seenPosts.contains(post.id)) continue;
        if (_limitReached(config.maxPosts, s.discoveredPosts) ||
            _limitReached(config.maxFiles, s.eligibleFiles)) {
          truncated = true;
          break;
        }
        seenPosts.add(post.id);
        newPostCount++;
        s.discoveredPosts++;

        for (final item in post.items) {
          if (_limitReached(config.maxFiles, s.eligibleFiles)) {
            truncated = true;
            break;
          }
          s.discoveredFiles++;
          if (!seenItems.add(item.itemKey)) {
            s.skippedDuplicateInBatchFiles++;
          } else if (completedKeys.contains(item.itemKey)) {
            s.skippedCompletedFiles++;
          } else if (config.skipUnsupportedOnly && !item.hasSupportedMirror) {
            s.skippedUnsupportedFiles++;
          } else {
            items.add(item);
            postsById[post.id] = post;
          }
        }
        if (truncated) break;
      }
      s.estimatedTotalPosts = math.max(
        s.estimatedTotalPosts ?? 0,
        s.discoveredPosts,
      );

      if (!config.dryRun && items.isNotEmpty && !token.isCrawlStopped) {
        final createdTasks = await downloadManager.enqueueItems(
          items,
          postsById: postsById,
          searchQuery: s.query,
          organizeModeOverride: config.organizeModeOverride,
          downloadDirectoryOverride: config.downloadDirectoryOverride,
          duplicatePolicyOverride: policy,
        );
        for (final task in createdTasks) {
          s.enqueuedTaskIds.add(task.id);
        }
      }

      emit(msg.batchPageDone(page));
      if (token.isCrawlStopped || truncated) return false;
      if (newPostCount == 0 || page >= s.totalPages!) return true;
      if (_limitsReached(s)) return false;
      page++;
      await _delay(config.pageDelay, token);
    }
    return false;
  }

  Future<SearchResultPage?> _fetch(
    String query,
    int page,
    int perPage,
    BatchDownloadConfig config,
    BatchCancelToken token,
  ) async {
    for (var retry = 0;; retry++) {
      if (token.isCrawlStopped) return null;
      try {
        return await _untilStopped(
          () => dataSource.search(query, page: page, perPage: perPage),
          token,
        );
      } catch (error) {
        if (token.isCrawlStopped) return null;
        if (!_retryable(error) || retry >= config.maxPageRetries) rethrow;
        await _delay(_retryBackoff(retry), token);
      }
    }
  }

  bool _retryable(Object error) {
    if (error is TimeoutException || error is SocketException) return true;
    if (error is GetComicsApiException) {
      final code = error.statusCode;
      return code == 429 || (code != null && code >= 500 && code <= 599);
    }
    return false;
  }

  Future<void> _drain(
    _BatchState s,
    BatchCancelToken token,
    void Function(String) emit,
  ) async {
    final done = Completer<void>();
    StreamSubscription<List<DownloadTask>>? subscription;
    int? lastActive;
    int? lastPaused;

    void cancel() {
      if (!done.isCompleted) done.complete();
    }

    void fail(Object error, StackTrace stackTrace) {
      if (!done.isCompleted) done.completeError(error, stackTrace);
    }

    void check() {
      if (done.isCompleted) return;
      try {
        var active = 0;
        var paused = 0;
        for (final task in downloadManager.tasks) {
          if (!s.enqueuedTaskIds.contains(task.id)) continue;
          if (task.status == DownloadStatus.paused) {
            paused++;
          } else if (!task.status.isTerminal) {
            active++;
          }
        }
        if (active == 0) {
          done.complete();
        } else if (active != lastActive || paused != lastPaused) {
          lastActive = active;
          lastPaused = paused;
          emit(downloadManager.messages.batchDrainingStatus(active, paused));
        }
      } catch (error, stackTrace) {
        fail(error, stackTrace);
      }
    }

    token._onCancel(cancel);
    try {
      if (!done.isCompleted) {
        subscription = downloadManager.tasksStream.listen(
          (_) => check(),
          onError: fail,
          onDone: () {
            check();
            if (!done.isCompleted) {
              fail(
                StateError(downloadManager.messages.batchTaskStreamClosed),
                StackTrace.current,
              );
            }
          },
        );
        check();
      }
      await done.future;
    } finally {
      token._offCancel(cancel);
      await subscription?.cancel();
    }
  }
}

Future<T?> _untilStopped<T extends Object>(
  Future<T> Function() operation,
  BatchCancelToken token,
) async {
  if (token.isCrawlStopped) return null;
  final done = Completer<T?>();
  void stop() {
    if (!done.isCompleted) done.complete(null);
  }

  token._onStop(stop);
  try {
    if (!done.isCompleted) {
      unawaited(
        Future<T>.sync(operation).then<void>(
          (value) {
            if (!done.isCompleted) done.complete(value);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!done.isCompleted) done.completeError(error, stackTrace);
          },
        ),
      );
    }
    return await done.future;
  } finally {
    token._offStop(stop);
  }
}

Future<void> _delay(Duration duration, BatchCancelToken token) async {
  if (duration <= Duration.zero || token.isCrawlStopped) return;
  final done = Completer<void>();
  final timer = Timer(duration, () {
    if (!done.isCompleted) done.complete();
  });
  void stop() {
    timer.cancel();
    if (!done.isCompleted) done.complete();
  }

  token._onStop(stop);
  try {
    await done.future;
  } finally {
    timer.cancel();
    token._offStop(stop);
  }
}
