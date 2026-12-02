import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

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

/// Orchestrates queue persistence, mirror fallback, DMCA error handling,
/// segmented downloads, duplicate skipping, and batch/per-file notifications.
class DownloadManager {
  DownloadManager({
    required AppStateStore store,
    MirrorResolverRegistry? resolverRegistry,
    NotificationService? notificationService,
    HttpClient? httpClient,
  })  : _store = store,
        _resolvers = resolverRegistry ?? MirrorResolverRegistry(),
        _notifications = notificationService ?? const NoopNotificationService(),
        _httpClient = httpClient ?? HttpClient(),
        _ownsHttpClient = httpClient == null;

  final AppStateStore _store;
  final MirrorResolverRegistry _resolvers;
  final NotificationService _notifications;
  final HttpClient _httpClient;
  final bool _ownsHttpClient;

  late AppSettings _settings;
  late ConnectionPoolGate _gate;
  late SegmentedDownloader _downloader;

  final List<DownloadTask> _tasks = [];
  final Map<String, CancelToken> _cancelTokens = {};
  final Set<String> _runningIds = {};
  final Set<String> _batchTaskIds = {};
  final _tasksController = StreamController<List<DownloadTask>>.broadcast();
  final _historyController = StreamController<List<HistoryEntry>>.broadcast();

  bool _initialized = false;
  bool _disposed = false;
  int _idSeq = 0;

  AppSettings get settings => _settings;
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

  /// Enqueues selected [DownloadItem]s from [posts] (or explicit item list).
  Future<List<DownloadTask>> enqueueItems(
    List<DownloadItem> items, {
    required Map<int, ComicPost> postsById,
    String? searchQuery,
    FolderOrganizeMode? organizeModeOverride,
    String? downloadDirectoryOverride,
    DuplicatePolicy? duplicatePolicyOverride,
  }) async {
    final created = <DownloadTask>[];
    final now = DateTime.now();

    for (final item in items) {
      // Avoid duplicate active/queued task for the exact same post+item.
      final existingActive = _tasks.any(
        (t) =>
            t.postId == item.postId &&
            t.itemKey == item.itemKey &&
            (t.status.isActive || t.status == DownloadStatus.paused),
      );
      if (existingActive) continue;

      final post = postsById[item.postId];
      final id = '${now.microsecondsSinceEpoch}_${_idSeq++}';
      final task = DownloadTask(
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
      );

      _tasks.insert(0, task);
      _batchTaskIds.add(task.id);
      created.add(task);
      await _store.saveTask(task);
    }

    _emitTasks();
    _scheduleQueue(
      organizeModeOverride: organizeModeOverride,
      downloadDirectoryOverride: downloadDirectoryOverride,
      duplicatePolicyOverride: duplicatePolicyOverride,
    );
    return created;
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
    _emitTasks();
  }

  void _scheduleQueue({
    FolderOrganizeMode? organizeModeOverride,
    String? downloadDirectoryOverride,
    DuplicatePolicy? duplicatePolicyOverride,
  }) {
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
      unawaited(
        _executeTask(
          next.id,
          organizeModeOverride: organizeModeOverride,
          downloadDirectoryOverride: downloadDirectoryOverride,
          duplicatePolicyOverride: duplicatePolicyOverride,
        ),
      );
    }
  }

  Future<void> _executeTask(
    String taskId, {
    FolderOrganizeMode? organizeModeOverride,
    String? downloadDirectoryOverride,
    DuplicatePolicy? duplicatePolicyOverride,
  }) async {
    final token = CancelToken();
    _cancelTokens[taskId] = token;

    try {
      var task = _getTask(taskId);
      if (task == null || token.isStopped) return;

      final dupPolicy = duplicatePolicyOverride ?? _settings.duplicatePolicy;
      final baseDir = downloadDirectoryOverride ?? _settings.downloadDirectory;
      final orgMode = organizeModeOverride ?? _settings.organizeMode;

      // Fast duplicate check via history when skip policy is active.
      final completedBefore =
          await _store.hasCompletedItem(task.postId, task.itemKey);
      if (completedBefore && dupPolicy == DuplicatePolicy.skip) {
        task = task.copyWith(
          status: DownloadStatus.skippedDuplicate,
          errorSummary: '이미 다운로드 완료된 항목입니다 (건너뜀)',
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
              message: '${mirror.host.displayName}은(는) 자동 다운로드 미지원(브라우저 필요)',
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
                errorSummary: '동일 파일이 이미 존재하여 건너뛰었습니다',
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
              _emitTasks();

              if (DateTime.now().difference(lastPersist).inSeconds >= 2) {
                lastPersist = DateTime.now();
                unawaited(_store.saveTask(nextState));
              }
            },
          );

          // Completed!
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
                title: '다운로드 완료',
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
    } finally {
      _cancelTokens.remove(taskId);
      _runningIds.remove(taskId);
      _maybeNotifyBatchFinished();
      _scheduleQueue(
        organizeModeOverride: organizeModeOverride,
        downloadDirectoryOverride: downloadDirectoryOverride,
        duplicatePolicyOverride: duplicatePolicyOverride,
      );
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

  static String _buildFailureSummary(
    DownloadStatus status,
    List<MirrorAttempt> attempts,
  ) {
    if (attempts.isEmpty) return '사용 가능한 다운로드 링크가 없습니다';
    return switch (status) {
      DownloadStatus.failedDmca =>
        'DMCA 또는 삭제로 인해 모든 자동 미러에서 다운로드할 수 없습니다',
      DownloadStatus.failedBrowserRequired =>
        '로그인/브라우저 인증이 필요한 미러만 남아 있습니다',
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
    if (_batchTaskIds.isEmpty) return;
    final batchTasks =
        _tasks.where((t) => _batchTaskIds.contains(t.id)).toList();
    if (batchTasks.isEmpty) return;
    final stillActive = batchTasks.any((t) => t.status.isActive);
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
              title: '다운로드 배치 종료',
              body: '성공 ${completed.length}개 · 실패/DMCA $dmcaOrFailed개 · 건너뜀 $skipped개',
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
        '완료 ${completed.length}개 (${_formatBytes(totalBytes)})',
      if (skipped > 0) '중복 건너뜀 $skipped개',
      if (dmcaOrFailed > 0) '실패/DMCA $dmcaOrFailed개',
    ];
    unawaited(
      _notifications.notify(
        DownloadNotificationEvent(
          title: dmcaOrFailed > 0 ? '다운로드 완료 (일부 실패)' : '다운로드 완료',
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
    await _store.saveTask(updated);
    _emitTasks();
  }

  void _emitTasks() {
    if (!_tasksController.isClosed) {
      _tasksController.add(List<DownloadTask>.unmodifiable(_tasks));
    }
  }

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
    await pauseAll();
    if (_ownsHttpClient) {
      _httpClient.close(force: true);
    }
    await _tasksController.close();
    await _historyController.close();
  }
}
