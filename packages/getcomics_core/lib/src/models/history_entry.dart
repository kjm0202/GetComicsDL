import 'mirror_link.dart';

/// Persistent record of a successfully downloaded item.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.postId,
    required this.postTitle,
    required this.postUrl,
    required this.itemKey,
    required this.itemLabel,
    required this.fileName,
    required this.savedPath,
    required this.fileSizeBytes,
    required this.mirrorHost,
    required this.completedAt,
    this.searchQuery,
  });

  final String id;
  final int postId;
  final String postTitle;
  final String postUrl;
  final String itemKey;
  final String itemLabel;
  final String fileName;
  final String savedPath;
  final int fileSizeBytes;
  final MirrorHost mirrorHost;
  final String? searchQuery;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'postTitle': postTitle,
        'postUrl': postUrl,
        'itemKey': itemKey,
        'itemLabel': itemLabel,
        'fileName': fileName,
        'savedPath': savedPath,
        'fileSizeBytes': fileSizeBytes,
        'mirrorHost': mirrorHost.name,
        'searchQuery': searchQuery,
        'completedAt': completedAt.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as String? ?? '',
        postId: json['postId'] as int? ?? 0,
        postTitle: json['postTitle'] as String? ?? '',
        postUrl: json['postUrl'] as String? ?? '',
        itemKey: json['itemKey'] as String? ?? '',
        itemLabel: json['itemLabel'] as String? ?? '',
        fileName: json['fileName'] as String? ?? '',
        savedPath: json['savedPath'] as String? ?? '',
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
        mirrorHost: MirrorHost.fromName(json['mirrorHost'] as String?),
        searchQuery: json['searchQuery'] as String?,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
