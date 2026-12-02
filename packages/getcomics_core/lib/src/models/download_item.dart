import 'mirror_link.dart';

/// A single downloadable file (or part/volume) extracted from a GetComics post.
class DownloadItem {
  const DownloadItem({
    required this.itemKey,
    required this.postId,
    required this.postTitle,
    required this.label,
    required this.mirrors,
    this.sizeLabel,
  });

  /// Deterministic key identifying this sub-item within [postId].
  final String itemKey;
  final int postId;
  final String postTitle;
  final String label;
  final String? sizeLabel;
  final List<MirrorLink> mirrors;

  bool get hasSupportedMirror =>
      mirrors.any((m) => m.support == MirrorSupport.supported);

  bool get isAllDeadOrLogin =>
      mirrors.isNotEmpty &&
      mirrors.every((m) => m.support != MirrorSupport.supported);

  List<MirrorLink> sortedMirrors(List<MirrorHost> priorityOrder) {
    final indexMap = <MirrorHost, int>{
      for (var i = 0; i < priorityOrder.length; i++) priorityOrder[i]: i,
    };
    final copy = List<MirrorLink>.from(mirrors);
    copy.sort((a, b) {
      final pa = indexMap[a.host] ?? (1000 + a.defaultPriority);
      final pb = indexMap[b.host] ?? (1000 + b.defaultPriority);
      if (pa != pb) return pa.compareTo(pb);
      return a.defaultPriority.compareTo(b.defaultPriority);
    });
    return copy;
  }

  Map<String, dynamic> toJson() => {
        'itemKey': itemKey,
        'postId': postId,
        'postTitle': postTitle,
        'label': label,
        'sizeLabel': sizeLabel,
        'mirrors': mirrors.map((m) => m.toJson()).toList(),
      };

  factory DownloadItem.fromJson(Map<String, dynamic> json) => DownloadItem(
        itemKey: json['itemKey'] as String? ?? '',
        postId: json['postId'] as int? ?? 0,
        postTitle: json['postTitle'] as String? ?? '',
        label: json['label'] as String? ?? '',
        sizeLabel: json['sizeLabel'] as String?,
        mirrors: (json['mirrors'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MirrorLink.fromJson)
            .toList(),
      );
}
