import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../l10n/core_messages.dart';
import '../models/app_settings.dart';
import '../models/comic_post.dart';
import '../models/download_item.dart';
import '../models/download_task.dart';
import '../models/history_entry.dart';
import '../models/mirror_link.dart';
import '../notification/notification_service.dart';
import '../organizer/folder_organizer.dart';
import '../resolver/mirror_resolver.dart';
import '../resolver/resolved_download.dart';
import '../storage/app_state_store.dart';
import 'segmented_downloader.dart';

class _TaskOverrides {
  const _TaskOverrides({
    this.organizeMode,
    this.downloadDirectory,
    this.duplicatePolicy,
  });

  final FolderOrganizeMode? organizeMode;
  final String? downloadDirectory;
  final DuplicatePolicy? duplicatePolicy;

  bool get isEmpty =>
      organizeMode == null &&
      downloadDirectory == null &&
      duplicatePolicy == null;
}

String _defaultSystemLocale() => Platform.localeName;

/// Orchestrates queue persistence, mirror fallback, DMCA error handling,
/// segmented downloads, duplicate skipping, and batch/per-file notifications.
class DownloadManager {
  DownloadManager({
    required AppStateStore store,
    MirrorResolverRegistry? resolverRegistry,
    NotificationService? notificationService,
    HttpClient? httpClient,
    String Function()? systemLocaleProvider,
  })  : _store = store,
        _resolvers = resolverRegistry ?? MirrorResolverRegistry(),
        _notifications = notificationService ?? const NoopNotificationService(),
        _httpClient = httpClient ?? HttpClient(),
        _ownsHttpClient = httpClient == null,
        _systemLocaleProvider = systemLocaleProvider ?? _defaultSystemLocale;

  final AppStateStore _store;
  final MirrorResolverRegistry _resolvers;
  final NotificationService _notifications;
  final HttpClient _httpClient;
  final bool _ownsHttpClient;
  final String Function() _systemLocaleProvider;

  late AppSettings _settings;
  late ConnectionPoolGate _gate;
  late SegmentedDownloader _downloader;

  final List<DownloadTask> _tasks = [];
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, _TaskOverrides> _taskOverrides = {};
  final Set<String> _runningIds = {};
  final Set<String> _batchTaskIds = {};
  final _tasksController = StreamController<List<DownloadTask>>.broadcast();
  final _historyController = StreamController<List<HistoryEntry>>.broadcast();

  bool _initialized = false;
  bool _disposed = false;
  int _idSeq = 0;
  int _batchDepth = 0;
  Timer? _progressEmitTimer;
  DateTime _lastProgressEmit = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void> _enqueueTail = Future<void>.value();

  AppSettings get settings => _settings;
  CoreMessages get messages => CoreMessages.resolve(
        _initialized ? _settings.languageCode : null,
        systemLocale: _systemLocaleProvider(),
      );
  List<DownloadTask> get tasks => List<DownloadTask>.unmodifiable(_tasks);
  Stream<List<DownloadTask>> get tasksStream => _tasksController.stream;
  Stream<List<HistoryEntry>> get historyStream => _historyController.stream;

  Future<void> initialize() async {
    if (_initialized) return;
    await _store.init();
    _settings = await _store.loadSettings();
    _gate = ConnectionPoolGate(_settings.maxTotalConnections);
    _downloader = SegmentedDownloader(
      client: _httpClient,
      connectionGate: _gate,
    );

    final recovered = await _store.recoverInterruptedTasks();
    _tasks
      ..clear()
      ..addAll(recovered);
    _initialized = true;
    _emitTasks();

    if (_settings.autoResumeOnStartup) {
      await resumeAll();
    } else {
      _scheduleQueue();
    }
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    _gate.maxConnections = updated.maxTotalConnections;
    await _store.saveSettings(updated);
    _scheduleQueue();
  }

  /// Suspends batch-completion notifications until matching [endBatch] is called.
  /// Supports nested calls via reference counting.
  void beginBatch() {
    _batchDepth++;
  }

  /// Releases a batch hold opened with [beginBatch] and triggers a deferred
  /// batch summary notification if all queued tasks have already settled.
  void endBatch() {
    if (_batchDepth == 0) {
      throw StateError('Unbalanced beginBatch/endBatch call');
    }
    _batchDepth--;
    if (_batchDepth == 0) {
      _maybeNotifyBatchFinished();
    }
  }

  Future<T> _serializeEnqueue<T>(Future<T> Function() operation) {
    final result = _enqueueTail.then((_) => operation());
    _enqueueTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  /// Enqueues selected [DownloadItem]s from [posts] (or explicit item list).
  Future<List<DownloadTask>> enqueueItems(
    List<DownloadItem> items, {
    required Map<int, ComicPost> postsById,
    String? searchQuery,
    FolderOrganizeMode? organizeModeOverride,
    String? downloadDirectoryOverride,
    DuplicatePolicy? duplicatePolicyOverride,
  }) {
    return _serializeEnqueue(() async {
      if (_disposed || items.isEmpty) return const [];

      final existingActiveKeys = <(int, String)>{
        for (final t in _tasks)
          if (t.status.isActive || t.status == DownloadStatus.paused)
            (t.postId, t.itemKey),
      };

      final created = <DownloadTask>[];
      final now = DateTime.now();

      for (final item in items) {
        final key = (item.postId, item.itemKey);
        if (!existingActiveKeys.add(key)) continue;

        final post = postsById[item.postId];
        final id = '${now.microsecondsSinceEpoch}_${_idSeq++}';
        created.add(
          DownloadTask(
            id: id,
            postId: item.postId,
            postTitle: item.postTitle,
            postUrl: post?.url ?? 'https://getcomics.org/?p=${item.postId}',
            searchQuery: searchQuery,
            itemKey: item.itemKey,
            itemLabel: item.label,
            mirrors: item.mirrors,
            status: DownloadStatus.queued,
            downloadedBytes: 0,
            bytesPerSecond: 0,
            segments: const [],
            usedSegmentedDownload: false,
            attempts: const [],
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      if (created.isEmpty) return const [];

      await _store.saveTasks(created);

      final overrides = _TaskOverrides(
        organizeMode: organizeModeOverride,
        downloadDirectory: downloadDirectoryOverride,
        duplicatePolicy: duplicatePolicyOverride,
      );

      _tasks.insertAll(0, created.reversed);
      for (final task in created) {
        _batchTaskIds.add(task.id);
        if (!overrides.isEmpty) {
          _taskOverrides[task.id] = overrides;
        }
      }

      _emitTasksNow();
      _scheduleQueue();
      return created;
    });
  }

  Future<void> pauseTask(String taskId) async {
    _cancelTokens[taskId]?.pause();
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx != -1 && _tasks[idx].status == DownloadStatus.queued) {
      _tasks[idx] = _tasks[idx].copyWith(
        status: DownloadStatus.paused,
        bytesPerSecond: 0,
        activeConnections: 0,
        updatedAt: DateTime.now(),
      );
      await _store.saveTask(_tasks[idx]);
      _emitTasks();
      _maybeNotifyBatchFinished();
    }
  }

  Future<void> resumeTask(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    if (task.status == DownloadStatus.paused ||
        task.status == DownloadStatus.failedRetryable) {
      _tasks[idx] = task.copyWith(
        status: DownloadStatus.queued,
        clearErrorSummary: true,
        updatedAt: DateTime.now(),
      );
      _batchTaskIds.add(taskId);
      await _store.saveTask(_tasks[idx]);
      _emitTasks();
      _scheduleQueue();
    }
  }

  Future<void> retryTask(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    _tasks[idx] = task.copyWith(
      status: DownloadStatus.queued,
      attempts: const [],
      clearErrorSummary: true,
      bytesPerSecond: 0,
      activeConnections: 0,
      updatedAt: DateTime.now(),
    );
    _batchTaskIds.add(taskId);
    await _store.saveTask(_tasks[idx]);
    _emitTasks();
    _scheduleQueue();
  }

  Future<void> cancelTask(String taskId) async {
    _cancelTokens[taskId]?.cancel();
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx != -1) {
      final task = _tasks[idx];
      if (!task.status.isTerminal) {
        _tasks[idx] = task.copyWith(
          status: DownloadStatus.cancelled,
          bytesPerSecond: 0,
          activeConnections: 0,
          updatedAt: DateTime.now(),
        );
        if (task.targetPath != null) {
          await SegmentedDownloader.cleanupPartFiles(task.targetPath!);
        }
        await _store.saveTask(_tasks[idx]);
        _emitTasks();
        _maybeNotifyBatchFinished();
      }
    }
  }

  Future<void> pauseAll() async {
    for (final task in List<DownloadTask>.from(_tasks)) {
      if (task.status.isActive) {
        await pauseTask(task.id);
      }
    }
  }

  Future<void> resumeAll() async {
    var anyResumed = false;
    for (var i = 0; i < _tasks.length; i++) {
      final t = _tasks[i];
      if (t.status == DownloadStatus.paused) {
        _tasks[i] = t.copyWith(
          status: DownloadStatus.queued,
          updatedAt: DateTime.now(),
        );
        _batchTaskIds.add(t.id);
        await _store.saveTask(_tasks[i]);
        anyResumed = true;
      }
    }
    if (anyResumed) {
      _emitTasks();
      _scheduleQueue();
    }
  }

  Future<void> clearCompleted() async {
    _tasks.removeWhere(
      (t) =>
          t.status == DownloadStatus.completed ||
          t.status == DownloadStatus.skippedDuplicate ||
          t.status == DownloadStatus.cancelled,
    );
    await _store.clearCompletedTasks();
    _emitTasksNow();
  }

  /// Retries all failed tasks in bulk. By default retries only [DownloadStatus.failedRetryable];
  /// set [includeDmca] to `true` to retry all failed tasks including DMCA/browser-required.
  Future<int> retryAllFailed({bool includeDmca = false}) async {
    final now = DateTime.now();
    final updated = <DownloadTask>[];
    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      final eligible = includeDmca
          ? task.status.isFailed
          : task.status == DownloadStatus.failedRetryable;
      if (!eligible) continue;

      final requeued = task.copyWith(
        status: DownloadStatus.queued,
        attempts: const [],
        clearErrorSummary: true,
        bytesPerSecond: 0,
        activeConnections: 0,
        updatedAt: now,
      );
      _tasks[i] = requeued;
      _batchTaskIds.add(requeued.id);
      updated.add(requeued);
    }

    if (updated.isEmpty) return 0;

    await _store.saveTasks(updated);
    _emitTasksNow();
    _scheduleQueue();
    return updated.length;
  }

  /// Cancels a targeted set of tasks cleanly (both running and queued/paused).
  Future<void> cancelTasks(Iterable<String> taskIds) async {
    final idSet = taskIds.toSet();
    if (idSet.isEmpty) return;

    final now = DateTime.now();
    final updated = <DownloadTask>[];
    final cleanupPaths = <String>[];

    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (!idSet.contains(task.id) || task.status.isTerminal) continue;

      _taskOverrides.remove(task.id);
      final token = _cancelTokens[task.id];
      token?.cancel();

      final cancelled = task.copyWith(
        status: DownloadStatus.cancelled,
        bytesPerSecond: 0,
        activeConnections: 0,
        updatedAt: now,
      );
      _tasks[i] = cancelled;
      updated.add(cancelled);
      if (token == null && task.targetPath != null) {
        cleanupPaths.add(task.targetPath!);
      }
    }

    for (final path in cleanupPaths) {
      await SegmentedDownloader.cleanupPartFiles(path);
    }

    if (updated.isNotEmpty) {
      await _store.saveTasks(updated);
      _emitTasksNow();
      _maybeNotifyBatchFinished();
    }
  }

  /// Cancels all non-terminal tasks (queued, resolving, downloading, and paused).
  Future<void> cancelAllActive() {
    final nonTerminalIds = [
      for (final task in _tasks)
        if (!task.status.isTerminal) task.id,
    ];
    return cancelTasks(nonTerminalIds);
  }

  void _scheduleQueue() {
    if (_disposed) return;
    while (_runningIds.length < _settings.maxConcurrentFiles) {
      // Pick oldest queued task first (FIFO).
      final next = _tasks.reversed.cast<DownloadTask?>().firstWhere(
            (t) =>
                t != null &&
                t.status == DownloadStatus.queued &&
                !_runningIds.contains(t.id),
            orElse: () => null,
          );
      if (next == null) break;
      _runningIds.add(next.id);
      unawaited(_executeTask(next.id));
    }
  }

  Future<void> _executeTask(String taskId) async {
    final token = CancelToken();
    _cancelTokens[taskId] = token;

    try {
      var task = _getTask(taskId);
      if (task == null || token.isStopped) return;

      final overrides = _taskOverrides[taskId];
      final dupPolicy = overrides?.duplicatePolicy ?? _settings.duplicatePolicy;
      final baseDir = overrides?.downloadDirectory ?? _settings.downloadDirectory;
      final orgMode = overrides?.organizeMode ?? _settings.organizeMode;

      // Fast duplicate check via history when skip policy is active.
      final completedBefore =
          await _store.hasCompletedItem(task.postId, task.itemKey);
      if (completedBefore && dupPolicy == DuplicatePolicy.skip) {
        task = task.copyWith(
          status: DownloadStatus.skippedDuplicate,
          errorSummary: messages.alreadyCompletedSkipped,
          updatedAt: DateTime.now(),
        );
        await _updateTask(task);
        return;
      }

      // Sort mirrors according to user's priority settings.
      final orderedMirrors = _sortMirrors(task.mirrors);
      final attempts = List<MirrorAttempt>.from(task.attempts);
      var lastPersist = DateTime.now();

      for (final mirror in orderedMirrors) {
        if (token.isStopped) {
          throw DownloadStoppedException(isCancelled: token.isCancelled);
        }

        if (!mirror.isAutomaticallyDownloadable) {
          attempts.add(
            MirrorAttempt(
              host: mirror.host,
              label: mirror.label,
              rawUrl: mirror.rawUrl,
              reason: switch (mirror.support) {
                MirrorSupport.requiresLogin => MirrorFailureReason.requiresLogin,
                MirrorSupport.deadHost => MirrorFailureReason.deadHost,
                _ => MirrorFailureReason.unsupported,
              },
              message: messages.mirrorRequiresBrowser(mirror.host.displayName),
              timestamp: DateTime.now(),
            ),
          );
          continue;
        }

        task = _getTask(taskId)!;
        await _updateTask(
          task.copyWith(
            status: DownloadStatus.resolving,
            activeMirrorHost: mirror.host,
            attempts: List<MirrorAttempt>.from(attempts),
            updatedAt: DateTime.now(),
          ),
        );

        try {
          final canReuseResolved = task.resolvedUrl != null &&
              task.activeMirrorHost == mirror.host &&
              task.targetPath != null &&
              mirror.host != MirrorHost.mega;

          late ResolvedDownload resolved;
          if (canReuseResolved) {
            resolved = ResolvedDownload(
              directUrl: Uri.parse(task.resolvedUrl!),
              fileName: task.resolvedFileName,
              contentLength: task.totalBytes,
              supportsRange: task.segments.isNotEmpty ||
                  task.downloadedBytes > 0,
              etag: task.etag,
              lastModified: task.lastModified,
            );
          } else {
            resolved = await _resolvers.resolve(mirror, _httpClient);
          }

          if (token.isStopped) {
            throw DownloadStoppedException(isCancelled: token.isCancelled);
          }

          final rawFileName = _deriveFileName(
            resolvedName: resolved.fileName,
            itemLabel: task.itemLabel,
            directUrl: resolved.directUrl,
          );

          final plannedTarget = task.targetPath ??
              FolderOrganizer.resolveTargetPath(
                baseDir: baseDir,
                mode: orgMode,
                fileName: rawFileName,
                searchQuery: task.searchQuery,
                postTitle: task.postTitle,
              );

          final dupRes = FolderOrganizer.resolveDuplicatePath(
            plannedTarget,
            dupPolicy,
            alreadyInHistory: completedBefore,
          );
          if (dupRes.shouldSkip) {
            task = _getTask(taskId)!;
            await _updateTask(
              task.copyWith(
                status: DownloadStatus.skippedDuplicate,
                resolvedFileName: p.basename(dupRes.resolvedPath),
                targetPath: dupRes.resolvedPath,
                errorSummary: messages.duplicateFileExistsSkipped,
                updatedAt: DateTime.now(),
              ),
            );
            return;
          }

          final finalTargetPath = dupRes.resolvedPath;
          task = _getTask(taskId)!;
          await _updateTask(
            task.copyWith(
              status: DownloadStatus.downloading,
              activeMirrorHost: mirror.host,
              resolvedUrl: resolved.directUrl.toString(),
              resolvedFileName: p.basename(finalTargetPath),
              targetPath: finalTargetPath,
              partPath: '$finalTargetPath.part',
              etag: resolved.etag,
              lastModified: resolved.lastModified,
              totalBytes: resolved.contentLength,
              updatedAt: DateTime.now(),
            ),
          );

          await _downloader.download(
            resolved: resolved,
            targetPath: finalTargetPath,
            segmentsPerFile: _settings.segmentsPerFile,
            minSegmentedBytes: _settings.minSegmentedBytes,
            cancelToken: token,
            existingSegments: task.segments,
            previousEtag: task.etag,
            previousLastModified: task.lastModified,
            onProgress: (update) {
              final cur = _getTask(taskId);
              if (cur == null || cur.status != DownloadStatus.downloading) {
                return;
              }
              final nextState = cur.copyWith(
                downloadedBytes: update.downloadedBytes,
                totalBytes: update.totalBytes ?? cur.totalBytes,
                bytesPerSecond: update.bytesPerSecond,
                segments: update.segments,
                usedSegmentedDownload: update.usedSegmentedDownload,
                activeConnections: update.activeConnections,
                updatedAt: DateTime.now(),
              );
              _replaceInMemory(nextState);
              _emitProgress();

              if (DateTime.now().difference(lastPersist).inSeconds >= 2) {
                lastPersist = DateTime.now();
                unawaited(_store.saveTask(nextState));
              }
            },
          );

          // Completed!
          if (token.isStopped) {
            throw DownloadStoppedException(isCancelled: token.isCancelled);
          }
          final completedAt = DateTime.now();
          final finalFile = File(finalTargetPath);
          final finalBytes =
              finalFile.existsSync() ? finalFile.lengthSync() : (_getTask(taskId)?.downloadedBytes ?? 0);

          final completedTask = _getTask(taskId)!.copyWith(
            status: DownloadStatus.completed,
            downloadedBytes: finalBytes,
            totalBytes: finalBytes,
            bytesPerSecond: 0,
            activeConnections: 0,
            attempts: List<MirrorAttempt>.from(attempts),
            completedAt: completedAt,
            updatedAt: completedAt,
          );
          await _updateTask(completedTask);

          await _store.addHistory(
            HistoryEntry(
              id: completedTask.id,
              postId: completedTask.postId,
              postTitle: completedTask.postTitle,
              postUrl: completedTask.postUrl,
              itemKey: completedTask.itemKey,
              itemLabel: completedTask.itemLabel,
              fileName: p.basename(finalTargetPath),
              savedPath: finalTargetPath,
              fileSizeBytes: finalBytes,
              mirrorHost: mirror.host,
              searchQuery: completedTask.searchQuery,
              completedAt: completedAt,
            ),
          );
          await _emitHistory();

          if (_settings.notificationMode == NotificationMode.perFile) {
            await _notifications.notify(
              DownloadNotificationEvent(
                title: messages.notificationDownloadCompleteTitle,
                body: '${p.basename(finalTargetPath)} (${_formatBytes(finalBytes)})',
                targetDirectory: p.dirname(finalTargetPath),
                isBatchSummary: false,
                playSound: _settings.notificationSound,
              ),
            );
          }
          return;
        } on DownloadStoppedException {
          rethrow;
        } on MirrorResolutionException catch (e) {
          attempts.add(
            MirrorAttempt(
              host: mirror.host,
              label: mirror.label,
              rawUrl: mirror.rawUrl,
              resolvedUrl: e.resolvedUrl,
              reason: e.reason,
              httpStatus: e.httpStatus,
              message: e.message,
              timestamp: DateTime.now(),
            ),
          );
          // Clear stale resolvedUrl before trying next mirror.
          final cur = _getTask(taskId);
          if (cur != null) {
            await _updateTask(
              cur.copyWith(
                clearResolvedUrl: true,
                clearEtag: true,
                clearLastModified: true,
                segments: const [],
                attempts: List<MirrorAttempt>.from(attempts),
                updatedAt: DateTime.now(),
              ),
            );
          }
        }
      }

      // All mirrors failed — classify overall failure accurately.
      if (token.isStopped) {
        throw DownloadStoppedException(isCancelled: token.isCancelled);
      }
      final failureStatus = _classifyOverallFailure(attempts);
      final summary = _buildFailureSummary(failureStatus, attempts);
      final failedTask = _getTask(taskId)!.copyWith(
        status: failureStatus,
        clearActiveMirrorHost: true,
        bytesPerSecond: 0,
        activeConnections: 0,
        attempts: attempts,
        errorSummary: summary,
        updatedAt: DateTime.now(),
      );
      await _updateTask(failedTask);
    } on DownloadStoppedException catch (stopped) {
      final cur = _getTask(taskId);
      if (cur != null) {
        if (stopped.isCancelled && cur.targetPath != null) {
          await SegmentedDownloader.cleanupPartFiles(cur.targetPath!);
        }
        await _updateTask(
          cur.copyWith(
            status: stopped.isCancelled
                ? DownloadStatus.cancelled
                : DownloadStatus.paused,
            bytesPerSecond: 0,
            activeConnections: 0,
            updatedAt: DateTime.now(),
          ),
        );
      }
    } catch (e) {
      if (token.isStopped) {
        final cur = _getTask(taskId);
        if (cur != null && cur.status != DownloadStatus.cancelled) {
          if (token.isCancelled && cur.targetPath != null) {
            await SegmentedDownloader.cleanupPartFiles(cur.targetPath!);
          }
          await _updateTask(
            cur.copyWith(
              status: token.isCancelled
                  ? DownloadStatus.cancelled
                  : DownloadStatus.paused,
              bytesPerSecond: 0,
              activeConnections: 0,
              updatedAt: DateTime.now(),
            ),
          );
        }
      } else {
        final cur = _getTask(taskId);
        if (cur != null) {
          await _updateTask(
            cur.copyWith(
              status: DownloadStatus.failedRetryable,
              bytesPerSecond: 0,
              activeConnections: 0,
              errorSummary: e.toString(),
              updatedAt: DateTime.now(),
            ),
          );
        }
      }
    } finally {
      _cancelTokens.remove(taskId);
      _runningIds.remove(taskId);
      final latest = _getTask(taskId);
      if (latest == null ||
          latest.status == DownloadStatus.completed ||
          latest.status == DownloadStatus.skippedDuplicate ||
          latest.status == DownloadStatus.cancelled) {
        _taskOverrides.remove(taskId);
      }
      _maybeNotifyBatchFinished();
      _scheduleQueue();
    }
  }

  List<MirrorLink> _sortMirrors(List<MirrorLink> mirrors) {
    final priorityMap = <MirrorHost, int>{
      for (var i = 0; i < _settings.mirrorPriorityOrder.length; i++)
        _settings.mirrorPriorityOrder[i]: i,
    };
    final sorted = List<MirrorLink>.from(mirrors);
    sorted.sort((a, b) {
      final pa = priorityMap[a.host] ?? (1000 + a.defaultPriority);
      final pb = priorityMap[b.host] ?? (1000 + b.defaultPriority);
      if (pa != pb) return pa.compareTo(pb);
      return a.defaultPriority.compareTo(b.defaultPriority);
    });
    return sorted;
  }

  static DownloadStatus _classifyOverallFailure(List<MirrorAttempt> attempts) {
    if (attempts.isEmpty) return DownloadStatus.failedRetryable;
    final hasPermanentDeletion = attempts.any(
      (a) =>
          a.reason == MirrorFailureReason.dmcaOrRemoved ||
          a.reason == MirrorFailureReason.notFound ||
          a.reason == MirrorFailureReason.expiredLink,
    );
    final hasRetryableNetwork = attempts.any(
      (a) =>
          a.reason == MirrorFailureReason.rateLimited ||
          a.reason == MirrorFailureReason.networkError,
    );
    final hasBrowserOnly = attempts.any(
      (a) =>
          a.reason == MirrorFailureReason.requiresLogin ||
          a.reason == MirrorFailureReason.unsupported ||
          a.reason == MirrorFailureReason.blockedByAntiBot,
    );

    if (hasRetryableNetwork) return DownloadStatus.failedRetryable;
    if (hasPermanentDeletion && !hasBrowserOnly) {
      return DownloadStatus.failedDmca;
    }
    if (hasBrowserOnly && !hasPermanentDeletion) {
      return DownloadStatus.failedBrowserRequired;
    }
    if (hasPermanentDeletion) return DownloadStatus.failedDmca;
    return DownloadStatus.failedBrowserRequired;
  }

  String _buildFailureSummary(
    DownloadStatus status,
    List<MirrorAttempt> attempts,
  ) {
    if (attempts.isEmpty) return messages.noDownloadLinksAvailable;
    return switch (status) {
      DownloadStatus.failedDmca => messages.allMirrorsDmcaOrRemoved,
      DownloadStatus.failedBrowserRequired =>
        messages.onlyBrowserAuthMirrorsRemain,
      _ => attempts.last.message,
    };
  }

  static String _deriveFileName({
    required String? resolvedName,
    required String itemLabel,
    required Uri directUrl,
  }) {
    if (resolvedName != null && resolvedName.trim().isNotEmpty) {
      final trimmed = resolvedName.trim();
      if (p.extension(trimmed).isNotEmpty) return trimmed;
    }
    final urlLast = directUrl.pathSegments.isNotEmpty
        ? Uri.decodeComponent(directUrl.pathSegments.last)
        : '';
    if (urlLast.isNotEmpty && p.extension(urlLast).isNotEmpty) {
      return urlLast;
    }
    final base = resolvedName?.trim().isNotEmpty == true
        ? resolvedName!.trim()
        : itemLabel;
    return '$base.cbz';
  }

  void _maybeNotifyBatchFinished() {
    if (_batchDepth > 0 || _batchTaskIds.isEmpty) return;
    final batchTasks =
        _tasks.where((t) => _batchTaskIds.contains(t.id)).toList();
    if (batchTasks.isEmpty) return;
    final stillActive = batchTasks.any(
      (t) =>
          t.status.isActive ||
          (t.status == DownloadStatus.cancelled && _runningIds.contains(t.id)),
    );
    if (stillActive) return;

    // All tasks in the current batch reached a non-active state (completed/failed/paused/skipped).
    final anyPaused = batchTasks.any((t) => t.status == DownloadStatus.paused);
    if (anyPaused) return;

    final completed =
        batchTasks.where((t) => t.status == DownloadStatus.completed).toList();
    final skipped = batchTasks
        .where((t) => t.status == DownloadStatus.skippedDuplicate)
        .length;
    final dmcaOrFailed = batchTasks.where((t) => t.status.isFailed).length;
    final totalBytes =
        completed.fold<int>(0, (sum, t) => sum + t.downloadedBytes);

    _batchTaskIds.clear();

    if (_settings.notificationMode == NotificationMode.off) return;
    if (_settings.notificationMode == NotificationMode.perFile) {
      if (dmcaOrFailed > 0 && _settings.notifyOnFailure) {
        unawaited(
          _notifications.notify(
            DownloadNotificationEvent(
              title: messages.notificationBatchEndedTitle,
              body: messages.notificationBatchEndedBody(
                completed.length,
                dmcaOrFailed,
                skipped,
              ),
              targetDirectory: _settings.downloadDirectory,
              isBatchSummary: true,
              hasFailures: true,
              playSound: _settings.notificationSound,
            ),
          ),
        );
      }
      return;
    }

    if (completed.isEmpty && dmcaOrFailed == 0 && skipped == 0) return;
    if (completed.isEmpty && !_settings.notifyOnFailure && skipped == 0) return;

    final parts = <String>[
      if (completed.isNotEmpty)
        messages.notificationCompletedCount(
          completed.length,
          _formatBytes(totalBytes),
        ),
      if (skipped > 0) messages.notificationSkippedCount(skipped),
      if (dmcaOrFailed > 0) messages.notificationFailedCount(dmcaOrFailed),
    ];
    unawaited(
      _notifications.notify(
        DownloadNotificationEvent(
          title: dmcaOrFailed > 0
              ? messages.notificationDownloadPartialFailTitle
              : messages.notificationDownloadCompleteTitle,
          body: parts.join(' · '),
          targetDirectory: _settings.downloadDirectory,
          isBatchSummary: true,
          hasFailures: dmcaOrFailed > 0,
          playSound: _settings.notificationSound,
        ),
      ),
    );
  }

  DownloadTask? _getTask(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _replaceInMemory(DownloadTask updated) {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _tasks[idx] = updated;
    }
  }

  Future<void> _updateTask(DownloadTask updated) async {
    _replaceInMemory(updated);
    if (_disposed) return;
    try {
      await _store.saveTask(updated);
    } catch (_) {
      if (_disposed) return;
      rethrow;
    }
    _emitTasks();
  }

  void _emitProgress() {
    if (_tasksController.isClosed) return;
    final now = DateTime.now();
    if (now.difference(_lastProgressEmit).inMilliseconds >= 50) {
      _lastProgressEmit = now;
      _progressEmitTimer?.cancel();
      _progressEmitTimer = null;
      _tasksController.add(List<DownloadTask>.unmodifiable(_tasks));
      return;
    }
    _progressEmitTimer ??= Timer(const Duration(milliseconds: 50), () {
      _progressEmitTimer = null;
      _lastProgressEmit = DateTime.now();
      if (!_tasksController.isClosed) {
        _tasksController.add(List<DownloadTask>.unmodifiable(_tasks));
      }
    });
  }

  void _emitTasksNow() {
    _progressEmitTimer?.cancel();
    _progressEmitTimer = null;
    _lastProgressEmit = DateTime.now();
    if (!_tasksController.isClosed) {
      _tasksController.add(List<DownloadTask>.unmodifiable(_tasks));
    }
  }

  void _emitTasks() => _emitTasksNow();

  Future<void> _emitHistory() async {
    if (!_historyController.isClosed) {
      final list = await _store.loadHistory();
      if (!_historyController.isClosed) {
        _historyController.add(list);
      }
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> dispose() async {
    _disposed = true;
    _progressEmitTimer?.cancel();
    _progressEmitTimer = null;
    await pauseAll();
    if (_ownsHttpClient) {
      _httpClient.close(force: true);
    }
    await _tasksController.close();
    await _historyController.close();
  }
}
