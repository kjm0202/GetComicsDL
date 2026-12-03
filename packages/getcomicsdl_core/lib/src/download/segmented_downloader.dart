import 'dart:async';
import 'dart:io';

import '../api/wp_rest_data_source.dart';
import '../models/download_task.dart';
import '../resolver/dmca_detector.dart';
import '../resolver/resolved_download.dart';

/// Cooperative cancellation token for pausing or cancelling in-flight downloads.
class CancelToken {
  bool _isCancelled = false;
  bool _isPaused = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _isCancelled;
  bool get isPaused => _isPaused;
  bool get isStopped => _isCancelled || _isPaused;

  void pause() {
    if (_isPaused || _isCancelled) return;
    _isPaused = true;
    _notify();
  }

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    _notify();
  }

  void addListener(void Function() cb) {
    if (isStopped) {
      cb();
      return;
    }
    _listeners.add(cb);
  }

  void _notify() {
    for (final cb in List<void Function()>.from(_listeners)) {
      try {
        cb();
      } catch (_) {}
    }
    _listeners.clear();
  }
}

/// Thrown internally when a task is paused or cancelled via [CancelToken].
class DownloadStoppedException implements Exception {
  const DownloadStoppedException({required this.isCancelled});
  final bool isCancelled;
}

/// Global connection pool semaphore capping total concurrent HTTP connections.
class ConnectionPoolGate {
  ConnectionPoolGate(this.maxConnections);

  int maxConnections;
  int _inUse = 0;
  final List<Completer<void>> _waiters = [];

  Future<void> acquire(CancelToken token) async {
    if (token.isStopped) {
      throw DownloadStoppedException(isCancelled: token.isCancelled);
    }
    if (_inUse < maxConnections) {
      _inUse++;
      return;
    }
    final completer = Completer<void>();
    _waiters.add(completer);
    token.addListener(() {
      if (!completer.isCompleted) {
        _waiters.remove(completer);
        completer.completeError(
          DownloadStoppedException(isCancelled: token.isCancelled),
        );
      }
    });
    await completer.future;
    if (token.isStopped) {
      release();
      throw DownloadStoppedException(isCancelled: token.isCancelled);
    }
  }

  void release() {
    if (_inUse > 0) _inUse--;
    while (_waiters.isNotEmpty && _inUse < maxConnections) {
      final next = _waiters.removeAt(0);
      if (!next.isCompleted) {
        _inUse++;
        next.complete();
      }
    }
  }
}

/// Progress snapshot emitted during single or multi-segment download.
class DownloadProgressUpdate {
  const DownloadProgressUpdate({
    required this.downloadedBytes,
    required this.totalBytes,
    required this.bytesPerSecond,
    required this.segments,
    required this.usedSegmentedDownload,
    required this.activeConnections,
  });

  final int downloadedBytes;
  final int? totalBytes;
  final double bytesPerSecond;
  final List<SegmentState> segments;
  final bool usedSegmentedDownload;
  final int activeConnections;
}

/// Executes single-stream or multi-segment HTTP Range downloads cleanly into
/// per-segment `.part.<index>` files and atomically merges them on completion.
class SegmentedDownloader {
  SegmentedDownloader({
    required HttpClient client,
    required ConnectionPoolGate connectionGate,
  })  : _client = client,
        _gate = connectionGate;

  final HttpClient _client;
  final ConnectionPoolGate _gate;

  Future<void> download({
    required ResolvedDownload resolved,
    required String targetPath,
    required int segmentsPerFile,
    required int minSegmentedBytes,
    required CancelToken cancelToken,
    required List<SegmentState> existingSegments,
    required String? previousEtag,
    required String? previousLastModified,
    required void Function(DownloadProgressUpdate update) onProgress,
  }) async {
    final targetFile = File(targetPath);
    if (!targetFile.parent.existsSync()) {
      targetFile.parent.createSync(recursive: true);
    }

    // Check whether existing partial state matches current server ETag/Last-Modified.
    var canResume = true;
    if (previousEtag != null &&
        resolved.etag != null &&
        previousEtag != resolved.etag) {
      canResume = false;
    }
    if (previousLastModified != null &&
        resolved.lastModified != null &&
        previousLastModified != resolved.lastModified) {
      canResume = false;
    }
    if (!canResume) {
      await cleanupPartFiles(targetPath);
    }

    final totalLength = resolved.contentLength;
    final shouldSegment = segmentsPerFile > 1 &&
        resolved.supportsRange &&
        totalLength != null &&
        totalLength >= minSegmentedBytes &&
        resolved.customStreamFactory == null;

    if (shouldSegment) {
      try {
        await _downloadSegmented(
          resolved: resolved,
          targetPath: targetPath,
          totalLength: totalLength,
          segmentCount: segmentsPerFile,
          cancelToken: cancelToken,
          existingSegments: canResume ? existingSegments : const [],
          onProgress: onProgress,
        );
        return;
      } on _DowngradeToSingleStreamException {
        // Clean partial segment files and fall back seamlessly to single stream.
        await cleanupPartFiles(targetPath);
      }
    }

    await _downloadSingleStream(
      resolved: resolved,
      targetPath: targetPath,
      totalLength: totalLength,
      cancelToken: cancelToken,
      allowResume: canResume && resolved.supportsRange,
      onProgress: onProgress,
    );
  }

  Future<void> _downloadSegmented({
    required ResolvedDownload resolved,
    required String targetPath,
    required int totalLength,
    required int segmentCount,
    required CancelToken cancelToken,
    required List<SegmentState> existingSegments,
    required void Function(DownloadProgressUpdate update) onProgress,
  }) async {
    final segments = _buildOrRestoreSegments(
      totalLength: totalLength,
      segmentCount: segmentCount,
      targetPath: targetPath,
      existing: existingSegments,
    );

    final startTime = DateTime.now();
    var lastEmit = DateTime.fromMillisecondsSinceEpoch(0);
    var activeConnections = 0;
    var lastBytesSnapshot =
        segments.fold<int>(0, (sum, s) => sum + s.downloadedBytes);
    var emaSpeed = 0.0;

    void emit({bool force = false}) {
      final now = DateTime.now();
      if (!force && now.difference(lastEmit).inMilliseconds < 220) return;
      final elapsedMs = now.difference(lastEmit).inMilliseconds;
      final totalDownloaded =
          segments.fold<int>(0, (sum, s) => sum + s.downloadedBytes);
      if (elapsedMs > 0 && lastEmit.millisecondsSinceEpoch > 0) {
        final instantSpeed =
            (totalDownloaded - lastBytesSnapshot) * 1000.0 / elapsedMs;
        emaSpeed = emaSpeed == 0 ? instantSpeed : (emaSpeed * 0.6 + instantSpeed * 0.4);
      } else {
        final totalSecs =
            now.difference(startTime).inMilliseconds.clamp(1, 1 << 30) / 1000.0;
        emaSpeed = totalDownloaded / totalSecs;
      }
      lastEmit = now;
      lastBytesSnapshot = totalDownloaded;

      onProgress(
        DownloadProgressUpdate(
          downloadedBytes: totalDownloaded,
          totalBytes: totalLength,
          bytesPerSecond: emaSpeed < 0 ? 0 : emaSpeed,
          segments: List<SegmentState>.from(segments),
          usedSegmentedDownload: true,
          activeConnections: activeConnections,
        ),
      );
    }

    emit(force: true);

    final segmentToken = CancelToken();
    cancelToken.addListener(() {
      if (cancelToken.isCancelled) {
        segmentToken.cancel();
      } else if (cancelToken.isPaused) {
        segmentToken.pause();
      }
    });

    Object? downgradeError;

    Future<void> runSegment(int idx) async {
      final seg = segments[idx];
      if (seg.completed) return;

      await _gate.acquire(segmentToken);
      activeConnections++;
      emit(force: true);

      final segFile = File(_segmentPath(targetPath, idx));
      IOSink? sink;
      HttpClientRequest? req;
      var aborted = false;

      void abortReq() {
        aborted = true;
        try {
          req?.abort();
        } catch (_) {}
      }

      segmentToken.addListener(abortReq);

      try {
        final rangeStart = seg.nextByteOffset;
        final rangeEnd = seg.endByte;
        final expectedRemaining = rangeEnd - rangeStart + 1;
        if (expectedRemaining <= 0) {
          segments[idx] = seg.copyWith(completed: true);
          return;
        }

        req = await _client.getUrl(resolved.directUrl);
        _applyRequestHeaders(req, resolved);
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=$rangeStart-$rangeEnd');
        final res = await req.close().timeout(const Duration(seconds: 30));

        if (res.statusCode == 429 || res.statusCode == 503) {
          await res.drain<void>();
          downgradeError ??= _DowngradeToSingleStreamException();
          segmentToken.cancel();
          return;
        }

        if (res.statusCode == 200 && rangeStart > 0) {
          await res.drain<void>();
          downgradeError ??= _DowngradeToSingleStreamException();
          segmentToken.cancel();
          return;
        }

        if (res.statusCode != 206 && !(res.statusCode == 200 && rangeStart == 0 && segmentCount == 1)) {
          final snippet = await _readSnippet(res);
          throw MirrorResolutionException(
            reason: DmcaDetector.classifyHttpStatus(
              res.statusCode,
              bodySnippet: snippet,
            ),
            httpStatus: res.statusCode,
            resolvedUrl: resolved.directUrl.toString(),
            message: 'Segment $idx received HTTP ${res.statusCode}',
          );
        }

        if (DmcaDetector.isHtmlContentType(
          res.headers.value(HttpHeaders.contentTypeHeader),
        )) {
          final snippet = await _readSnippet(res);
          final detected = DmcaDetector.detectFailureFromHtmlBody(snippet);
          throw MirrorResolutionException(
            reason: detected ?? MirrorFailureReason.htmlErrorPage,
            httpStatus: res.statusCode,
            resolvedUrl: resolved.directUrl.toString(),
            message: 'Segment $idx returned HTML instead of binary content',
          );
        }

        sink = segFile.openWrite(
          mode: seg.downloadedBytes > 0 ? FileMode.append : FileMode.write,
        );

        var firstChunk = true;
        var currentBytes = seg.downloadedBytes;
        final segTotal = seg.totalBytes;

        await for (final chunk in res.timeout(const Duration(seconds: 45))) {
          if (aborted || segmentToken.isStopped) {
            throw DownloadStoppedException(isCancelled: cancelToken.isCancelled);
          }
          if (firstChunk) {
            firstChunk = false;
            if (idx == 0 &&
                DmcaDetector.isArchiveFileName(
                  resolved.fileName ?? targetPath,
                ) &&
                DmcaDetector.looksLikeHtmlBytes(chunk)) {
              throw MirrorResolutionException(
                reason: MirrorFailureReason.htmlErrorPage,
                httpStatus: res.statusCode,
                resolvedUrl: resolved.directUrl.toString(),
                message: 'Payload begins with HTML tag instead of comic archive',
              );
            }
          }

          final remainingAllowed = segTotal - currentBytes;
          if (remainingAllowed <= 0) break;
          final toWrite = chunk.length <= remainingAllowed
              ? chunk
              : chunk.sublist(0, remainingAllowed);

          sink.add(toWrite);
          currentBytes += toWrite.length;
          segments[idx] = segments[idx].copyWith(
            downloadedBytes: currentBytes,
            completed: currentBytes >= segTotal,
          );
          emit();
        }

        await sink.flush();
        await sink.close();
        sink = null;

        if (segments[idx].downloadedBytes < segTotal) {
          throw MirrorResolutionException(
            reason: MirrorFailureReason.networkError,
            resolvedUrl: resolved.directUrl.toString(),
            message:
                'Segment $idx truncated (${segments[idx].downloadedBytes}/$segTotal bytes)',
          );
        }
        segments[idx] = segments[idx].copyWith(completed: true);
      } on DownloadStoppedException {
        rethrow;
      } on MirrorResolutionException {
        rethrow;
      } catch (e) {
        if (aborted || cancelToken.isStopped) {
          throw DownloadStoppedException(isCancelled: cancelToken.isCancelled);
        }
        throw MirrorResolutionException(
          reason: MirrorFailureReason.networkError,
          resolvedUrl: resolved.directUrl.toString(),
          message: 'Segment $idx error: $e',
        );
      } finally {
        try {
          await sink?.flush();
          await sink?.close();
        } catch (_) {}
        activeConnections = (activeConnections - 1).clamp(0, 64);
        _gate.release();
        emit(force: true);
      }
    }

    try {
      await Future.wait([
        for (var i = 0; i < segments.length; i++) runSegment(i),
      ]);
    } catch (e) {
      if (downgradeError != null) {
        throw downgradeError!;
      }
      rethrow;
    }

    if (downgradeError != null) {
      throw downgradeError!;
    }
    if (cancelToken.isStopped) {
      throw DownloadStoppedException(isCancelled: cancelToken.isCancelled);
    }

    // Merge segment files sequentially into .part, verify total length, and atomic rename.
    final mergedPart = File('$targetPath.part');
    final outSink = mergedPart.openWrite(mode: FileMode.write);
    var mergedBytes = 0;
    try {
      for (var i = 0; i < segments.length; i++) {
        final segFile = File(_segmentPath(targetPath, i));
        await for (final chunk in segFile.openRead()) {
          outSink.add(chunk);
          mergedBytes += chunk.length;
        }
      }
      await outSink.flush();
    } finally {
      await outSink.close();
    }

    if (mergedBytes != totalLength) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.networkError,
        resolvedUrl: resolved.directUrl.toString(),
        message: 'Merged byte mismatch: $mergedBytes != $totalLength',
      );
    }

    final targetFile = File(targetPath);
    if (targetFile.existsSync()) {
      targetFile.deleteSync();
    }
    mergedPart.renameSync(targetPath);
    await cleanupPartFiles(targetPath);
  }

  Future<void> _downloadSingleStream({
    required ResolvedDownload resolved,
    required String targetPath,
    required int? totalLength,
    required CancelToken cancelToken,
    required bool allowResume,
    required void Function(DownloadProgressUpdate update) onProgress,
  }) async {
    await _gate.acquire(cancelToken);
    final partFile = File('$targetPath.part');
    IOSink? sink;
    HttpClientRequest? req;
    StreamSubscription<List<int>>? customSub;
    var aborted = false;

    cancelToken.addListener(() {
      aborted = true;
      try {
        req?.abort();
      } catch (_) {}
      customSub?.cancel();
    });

    try {
      var existingBytes = 0;
      if (allowResume && partFile.existsSync()) {
        existingBytes = partFile.lengthSync();
        if (totalLength != null && existingBytes >= totalLength) {
          if (existingBytes == totalLength) {
            final target = File(targetPath);
            if (target.existsSync()) target.deleteSync();
            partFile.renameSync(targetPath);
            return;
          }
          existingBytes = 0;
          partFile.deleteSync();
        }
      } else if (partFile.existsSync()) {
        partFile.deleteSync();
      }

      late Stream<List<int>> byteStream;
      var statusCode = 200;
      var effectiveTotal = totalLength;
      var appending = false;

      if (resolved.customStreamFactory != null) {
        appending = existingBytes > 0 && allowResume;
        byteStream = resolved.customStreamFactory!(appending ? existingBytes : 0);
      } else {
        req = await _client.getUrl(resolved.directUrl);
        _applyRequestHeaders(req, resolved);
        if (allowResume && existingBytes > 0) {
          req.headers.set(HttpHeaders.rangeHeader, 'bytes=$existingBytes-');
        }
        final res = await req.close().timeout(const Duration(seconds: 30));
        statusCode = res.statusCode;

        if (statusCode >= 400) {
          final snippet = await _readSnippet(res);
          throw MirrorResolutionException(
            reason: DmcaDetector.classifyHttpStatus(
              statusCode,
              bodySnippet: snippet,
            ),
            httpStatus: statusCode,
            resolvedUrl: resolved.directUrl.toString(),
            message: 'Single-stream download returned HTTP $statusCode',
          );
        }

        if (DmcaDetector.isHtmlContentType(
          res.headers.value(HttpHeaders.contentTypeHeader),
        )) {
          final snippet = await _readSnippet(res);
          final detected = DmcaDetector.detectFailureFromHtmlBody(snippet);
          throw MirrorResolutionException(
            reason: detected ?? MirrorFailureReason.htmlErrorPage,
            httpStatus: statusCode,
            resolvedUrl: resolved.directUrl.toString(),
            message: 'Mirror returned HTML instead of comic archive',
          );
        }

        if (statusCode == 206 && existingBytes > 0) {
          appending = true;
        } else {
          existingBytes = 0;
          appending = false;
          final cl = res.contentLength;
          if (cl > 0) effectiveTotal ??= cl;
        }
        byteStream = res.timeout(const Duration(seconds: 45));
      }

      sink = partFile.openWrite(
        mode: appending ? FileMode.append : FileMode.write,
      );

      var downloaded = existingBytes;
      var firstChunk = true;
      var lastEmit = DateTime.now();
      var lastBytes = downloaded;
      var emaSpeed = 0.0;

      onProgress(
        DownloadProgressUpdate(
          downloadedBytes: downloaded,
          totalBytes: effectiveTotal,
          bytesPerSecond: 0,
          segments: const [],
          usedSegmentedDownload: false,
          activeConnections: 1,
        ),
      );

      final completer = Completer<void>();
      customSub = byteStream.listen(
        (chunk) {
          if (aborted || cancelToken.isStopped) {
            if (!completer.isCompleted) {
              completer.completeError(
                DownloadStoppedException(isCancelled: cancelToken.isCancelled),
              );
            }
            return;
          }
          if (firstChunk) {
            firstChunk = false;
            if (!appending &&
                DmcaDetector.isArchiveFileName(
                  resolved.fileName ?? targetPath,
                ) &&
                DmcaDetector.looksLikeHtmlBytes(chunk)) {
              if (!completer.isCompleted) {
                completer.completeError(
                  MirrorResolutionException(
                    reason: MirrorFailureReason.htmlErrorPage,
                    httpStatus: statusCode,
                    resolvedUrl: resolved.directUrl.toString(),
                    message: 'Downloaded bytes begin with HTML markup',
                  ),
                );
              }
              return;
            }
          }
          sink!.add(chunk);
          downloaded += chunk.length;
          final now = DateTime.now();
          final elapsedMs = now.difference(lastEmit).inMilliseconds;
          if (elapsedMs >= 220) {
            final inst = (downloaded - lastBytes) * 1000.0 / elapsedMs;
            emaSpeed = emaSpeed == 0 ? inst : (emaSpeed * 0.6 + inst * 0.4);
            lastEmit = now;
            lastBytes = downloaded;
            onProgress(
              DownloadProgressUpdate(
                downloadedBytes: downloaded,
                totalBytes: effectiveTotal,
                bytesPerSecond: emaSpeed < 0 ? 0 : emaSpeed,
                segments: const [],
                usedSegmentedDownload: false,
                activeConnections: 1,
              ),
            );
          }
        },
        onError: (Object err, StackTrace st) {
          if (!completer.isCompleted) {
            if (aborted || cancelToken.isStopped) {
              completer.completeError(
                DownloadStoppedException(isCancelled: cancelToken.isCancelled),
              );
            } else if (err is MirrorResolutionException) {
              completer.completeError(err, st);
            } else {
              completer.completeError(
                MirrorResolutionException(
                  reason: MirrorFailureReason.networkError,
                  resolvedUrl: resolved.directUrl.toString(),
                  message: err.toString(),
                ),
                st,
              );
            }
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        cancelOnError: true,
      );

      await completer.future;
      await sink.flush();
      await sink.close();
      sink = null;

      if (effectiveTotal != null && downloaded < effectiveTotal) {
        throw MirrorResolutionException(
          reason: MirrorFailureReason.networkError,
          resolvedUrl: resolved.directUrl.toString(),
          message: 'Download truncated ($downloaded/$effectiveTotal bytes)',
        );
      }

      final target = File(targetPath);
      if (target.existsSync()) target.deleteSync();
      partFile.renameSync(targetPath);
      onProgress(
        DownloadProgressUpdate(
          downloadedBytes: downloaded,
          totalBytes: effectiveTotal ?? downloaded,
          bytesPerSecond: 0,
          segments: const [],
          usedSegmentedDownload: false,
          activeConnections: 0,
        ),
      );
    } finally {
      await customSub?.cancel();
      try {
        await sink?.flush();
        await sink?.close();
      } catch (_) {}
      _gate.release();
    }
  }

  static List<SegmentState> _buildOrRestoreSegments({
    required int totalLength,
    required int segmentCount,
    required String targetPath,
    required List<SegmentState> existing,
  }) {
    if (existing.length == segmentCount) {
      final restored = <SegmentState>[];
      var valid = true;
      for (final seg in existing) {
        final f = File(_segmentPath(targetPath, seg.index));
        final onDisk = f.existsSync() ? f.lengthSync() : 0;
        if (onDisk > seg.totalBytes) {
          valid = false;
          break;
        }
        restored.add(
          seg.copyWith(
            downloadedBytes: onDisk,
            completed: onDisk == seg.totalBytes,
          ),
        );
      }
      if (valid) return restored;
    }

    // Fresh segment partitioning.
    final chunkSize = totalLength ~/ segmentCount;
    final segments = <SegmentState>[];
    var start = 0;
    for (var i = 0; i < segmentCount; i++) {
      final end = (i == segmentCount - 1) ? totalLength - 1 : start + chunkSize - 1;
      final f = File(_segmentPath(targetPath, i));
      if (f.existsSync()) f.deleteSync();
      segments.add(
        SegmentState(
          index: i,
          startByte: start,
          endByte: end,
          downloadedBytes: 0,
          completed: false,
        ),
      );
      start = end + 1;
    }
    return segments;
  }

  static String _segmentPath(String targetPath, int index) =>
      '$targetPath.part.$index';

  static Future<void> cleanupPartFiles(String targetPath) async {
    final basePart = File('$targetPath.part');
    if (basePart.existsSync()) {
      basePart.deleteSync();
    }
    final dir = basePart.parent;
    final prefix = '${File(targetPath).uri.pathSegments.last}.part.';
    if (dir.existsSync()) {
      for (final entity in dir.listSync()) {
        if (entity is File && entity.uri.pathSegments.last.startsWith(prefix)) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
    }
  }

  static void _applyRequestHeaders(
    HttpClientRequest req,
    ResolvedDownload resolved,
  ) {
    req.headers.set(
      HttpHeaders.userAgentHeader,
      WpRestDataSource.defaultUserAgent,
    );
    resolved.headers.forEach((k, v) => req.headers.set(k, v));
  }

  static Future<String> _readSnippet(HttpClientResponse res) async {
    final chunks = <int>[];
    try {
      await for (final c in res.timeout(const Duration(seconds: 8))) {
        chunks.addAll(c);
        if (chunks.length >= 16384) break;
      }
    } catch (_) {}
    return String.fromCharCodes(chunks.take(16384));
  }
}

class _DowngradeToSingleStreamException implements Exception {}
