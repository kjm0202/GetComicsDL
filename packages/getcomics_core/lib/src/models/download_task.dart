import 'mirror_link.dart';

/// Current lifecycle state of a queued or executed download task.
enum DownloadStatus {
  queued,
  resolving,
  downloading,
  paused,
  completed,
  skippedDuplicate,
  failedDmca,
  failedBrowserRequired,
  failedRetryable,
  cancelled;

  bool get isActive =>
      this == DownloadStatus.queued ||
      this == DownloadStatus.resolving ||
      this == DownloadStatus.downloading;

  bool get isFailed =>
      this == DownloadStatus.failedDmca ||
      this == DownloadStatus.failedBrowserRequired ||
      this == DownloadStatus.failedRetryable;

  bool get isTerminal =>
      this == DownloadStatus.completed ||
      this == DownloadStatus.skippedDuplicate ||
      this == DownloadStatus.cancelled ||
      isFailed;

  static DownloadStatus fromName(String? value) {
    for (final s in DownloadStatus.values) {
      if (s.name == value) return s;
    }
    return DownloadStatus.queued;
  }
}

/// Detailed failure classification for mirror resolution and download attempts.
enum MirrorFailureReason {
  dmcaOrRemoved,
  notFound,
  rateLimited,
  expiredLink,
  htmlErrorPage,
  requiresLogin,
  deadHost,
  blockedByAntiBot,
  networkError,
  unsupported;

  bool get isPermanentDeletion =>
      this == MirrorFailureReason.dmcaOrRemoved ||
      this == MirrorFailureReason.notFound ||
      this == MirrorFailureReason.expiredLink ||
      this == MirrorFailureReason.deadHost;

  static MirrorFailureReason fromName(String? value) {
    for (final r in MirrorFailureReason.values) {
      if (r.name == value) return r;
    }
    return MirrorFailureReason.networkError;
  }
}

/// Record of a single mirror attempt during task execution.
class MirrorAttempt {
  const MirrorAttempt({
    required this.host,
    required this.label,
    required this.rawUrl,
    required this.reason,
    required this.message,
    required this.timestamp,
    this.resolvedUrl,
    this.httpStatus,
  });

  final MirrorHost host;
  final String label;
  final String rawUrl;
  final String? resolvedUrl;
  final MirrorFailureReason reason;
  final int? httpStatus;
  final String message;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'host': host.name,
        'label': label,
        'rawUrl': rawUrl,
        'resolvedUrl': resolvedUrl,
        'reason': reason.name,
        'httpStatus': httpStatus,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
      };

  factory MirrorAttempt.fromJson(Map<String, dynamic> json) => MirrorAttempt(
        host: MirrorHost.fromName(json['host'] as String?),
        label: json['label'] as String? ?? '',
        rawUrl: json['rawUrl'] as String? ?? '',
        resolvedUrl: json['resolvedUrl'] as String?,
        reason: MirrorFailureReason.fromName(json['reason'] as String?),
        httpStatus: json['httpStatus'] as int?,
        message: json['message'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Byte-range segment progress for multi-connection / resumable downloads.
class SegmentState {
  const SegmentState({
    required this.index,
    required this.startByte,
    required this.endByte,
    required this.downloadedBytes,
    required this.completed,
  });

  final int index;
  final int startByte;
  final int endByte;
  final int downloadedBytes;
  final bool completed;

  int get totalBytes => endByte - startByte + 1;
  int get nextByteOffset => startByte + downloadedBytes;

  SegmentState copyWith({
    int? downloadedBytes,
    bool? completed,
  }) =>
      SegmentState(
        index: index,
        startByte: startByte,
        endByte: endByte,
        downloadedBytes: downloadedBytes ?? this.downloadedBytes,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'index': index,
        'startByte': startByte,
        'endByte': endByte,
        'downloadedBytes': downloadedBytes,
        'completed': completed,
      };

  factory SegmentState.fromJson(Map<String, dynamic> json) => SegmentState(
        index: json['index'] as int? ?? 0,
        startByte: json['startByte'] as int? ?? 0,
        endByte: json['endByte'] as int? ?? 0,
        downloadedBytes: json['downloadedBytes'] as int? ?? 0,
        completed: json['completed'] as bool? ?? false,
      );
}

/// Persistent download queue task.
class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.postId,
    required this.postTitle,
    required this.postUrl,
    required this.itemKey,
    required this.itemLabel,
    required this.mirrors,
    required this.status,
    required this.downloadedBytes,
    required this.bytesPerSecond,
    required this.segments,
    required this.usedSegmentedDownload,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
    this.searchQuery,
    this.activeMirrorHost,
    this.resolvedUrl,
    this.resolvedFileName,
    this.targetPath,
    this.partPath,
    this.etag,
    this.lastModified,
    this.totalBytes,
    this.errorSummary,
    this.completedAt,
    this.activeConnections = 0,
  });

  final String id;
  final int postId;
  final String postTitle;
  final String postUrl;
  final String? searchQuery;
  final String itemKey;
  final String itemLabel;
  final List<MirrorLink> mirrors;
  final DownloadStatus status;
  final MirrorHost? activeMirrorHost;
  final String? resolvedUrl;
  final String? resolvedFileName;
  final String? targetPath;
  final String? partPath;
  final String? etag;
  final String? lastModified;
  final int? totalBytes;
  final int downloadedBytes;
  final double bytesPerSecond;
  final List<SegmentState> segments;
  final bool usedSegmentedDownload;
  final int activeConnections;
  final List<MirrorAttempt> attempts;
  final String? errorSummary;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  double? get progress {
    final total = totalBytes;
    if (total == null || total <= 0) return null;
    return (downloadedBytes / total).clamp(0.0, 1.0);
  }

  Duration? get estimatedRemaining {
    final total = totalBytes;
    if (total == null || total <= downloadedBytes || bytesPerSecond <= 1) {
      return null;
    }
    final remainingSeconds = ((total - downloadedBytes) / bytesPerSecond).round();
    return Duration(seconds: remainingSeconds);
  }

  DownloadTask copyWith({
    DownloadStatus? status,
    MirrorHost? activeMirrorHost,
    bool clearActiveMirrorHost = false,
    String? resolvedUrl,
    bool clearResolvedUrl = false,
    String? resolvedFileName,
    String? targetPath,
    String? partPath,
    String? etag,
    bool clearEtag = false,
    String? lastModified,
    bool clearLastModified = false,
    int? totalBytes,
    int? downloadedBytes,
    double? bytesPerSecond,
    List<SegmentState>? segments,
    bool? usedSegmentedDownload,
    int? activeConnections,
    List<MirrorAttempt>? attempts,
    String? errorSummary,
    bool clearErrorSummary = false,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) =>
      DownloadTask(
        id: id,
        postId: postId,
        postTitle: postTitle,
        postUrl: postUrl,
        searchQuery: searchQuery,
        itemKey: itemKey,
        itemLabel: itemLabel,
        mirrors: mirrors,
        status: status ?? this.status,
        activeMirrorHost: clearActiveMirrorHost
            ? null
            : (activeMirrorHost ?? this.activeMirrorHost),
        resolvedUrl: clearResolvedUrl ? null : (resolvedUrl ?? this.resolvedUrl),
        resolvedFileName: resolvedFileName ?? this.resolvedFileName,
        targetPath: targetPath ?? this.targetPath,
        partPath: partPath ?? this.partPath,
        etag: clearEtag ? null : (etag ?? this.etag),
        lastModified:
            clearLastModified ? null : (lastModified ?? this.lastModified),
        totalBytes: totalBytes ?? this.totalBytes,
        downloadedBytes: downloadedBytes ?? this.downloadedBytes,
        bytesPerSecond: bytesPerSecond ?? this.bytesPerSecond,
        segments: segments ?? this.segments,
        usedSegmentedDownload:
            usedSegmentedDownload ?? this.usedSegmentedDownload,
        activeConnections: activeConnections ?? this.activeConnections,
        attempts: attempts ?? this.attempts,
        errorSummary:
            clearErrorSummary ? null : (errorSummary ?? this.errorSummary),
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        completedAt: completedAt ?? this.completedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'postTitle': postTitle,
        'postUrl': postUrl,
        'searchQuery': searchQuery,
        'itemKey': itemKey,
        'itemLabel': itemLabel,
        'mirrors': mirrors.map((m) => m.toJson()).toList(),
        'status': status.name,
        'activeMirrorHost': activeMirrorHost?.name,
        'resolvedUrl': resolvedUrl,
        'resolvedFileName': resolvedFileName,
        'targetPath': targetPath,
        'partPath': partPath,
        'etag': etag,
        'lastModified': lastModified,
        'totalBytes': totalBytes,
        'downloadedBytes': downloadedBytes,
        'bytesPerSecond': bytesPerSecond,
        'segments': segments.map((s) => s.toJson()).toList(),
        'usedSegmentedDownload': usedSegmentedDownload,
        'attempts': attempts.map((a) => a.toJson()).toList(),
        'errorSummary': errorSummary,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory DownloadTask.fromJson(Map<String, dynamic> json) => DownloadTask(
        id: json['id'] as String? ?? '',
        postId: json['postId'] as int? ?? 0,
        postTitle: json['postTitle'] as String? ?? '',
        postUrl: json['postUrl'] as String? ?? '',
        searchQuery: json['searchQuery'] as String?,
        itemKey: json['itemKey'] as String? ?? '',
        itemLabel: json['itemLabel'] as String? ?? '',
        mirrors: (json['mirrors'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MirrorLink.fromJson)
            .toList(),
        status: DownloadStatus.fromName(json['status'] as String?),
        activeMirrorHost: json['activeMirrorHost'] != null
            ? MirrorHost.fromName(json['activeMirrorHost'] as String?)
            : null,
        resolvedUrl: json['resolvedUrl'] as String?,
        resolvedFileName: json['resolvedFileName'] as String?,
        targetPath: json['targetPath'] as String?,
        partPath: json['partPath'] as String?,
        etag: json['etag'] as String?,
        lastModified: json['lastModified'] as String?,
        totalBytes: json['totalBytes'] as int?,
        downloadedBytes: json['downloadedBytes'] as int? ?? 0,
        bytesPerSecond: (json['bytesPerSecond'] as num?)?.toDouble() ?? 0.0,
        segments: (json['segments'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SegmentState.fromJson)
            .toList(),
        usedSegmentedDownload:
            json['usedSegmentedDownload'] as bool? ?? false,
        attempts: (json['attempts'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MirrorAttempt.fromJson)
            .toList(),
        errorSummary: json['errorSummary'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
      );
}
