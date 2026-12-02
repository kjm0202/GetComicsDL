/// Supported file hosting mirrors encountered on GetComics.
enum MirrorHost {
  mainServer,
  mirrorServer,
  pixeldrain,
  mediafire,
  mega,
  goFile,
  vikingFile,
  dataNodes,
  uFile,
  weTransfer,
  terabox,
  zippyshare,
  unknown;

  String get displayName => switch (this) {
        MirrorHost.mainServer => 'Main Server',
        MirrorHost.mirrorServer => 'Mirror Server',
        MirrorHost.pixeldrain => 'Pixeldrain',
        MirrorHost.mediafire => 'MediaFire',
        MirrorHost.mega => 'MEGA',
        MirrorHost.goFile => 'GoFile',
        MirrorHost.vikingFile => 'VikingFile',
        MirrorHost.dataNodes => 'DataNodes',
        MirrorHost.uFile => 'UFile',
        MirrorHost.weTransfer => 'WeTransfer',
        MirrorHost.terabox => 'TeraBox',
        MirrorHost.zippyshare => 'Zippyshare',
        MirrorHost.unknown => 'Unknown',
      };

  static MirrorHost fromName(String? value) {
    if (value == null) return MirrorHost.unknown;
    for (final host in MirrorHost.values) {
      if (host.name == value) return host;
    }
    return MirrorHost.unknown;
  }
}

/// Whether a mirror can be downloaded automatically without login.
enum MirrorSupport {
  supported,
  requiresLogin,
  deadHost,
  unsupported;

  static MirrorSupport fromName(String? value) {
    if (value == null) return MirrorSupport.unsupported;
    for (final s in MirrorSupport.values) {
      if (s.name == value) return s;
    }
    return MirrorSupport.unsupported;
  }
}

/// Default mirror priority order (lower index = higher priority).
const List<MirrorHost> defaultMirrorPriorityOrder = [
  MirrorHost.mainServer,
  MirrorHost.mirrorServer,
  MirrorHost.pixeldrain,
  MirrorHost.mediafire,
  MirrorHost.mega,
  MirrorHost.goFile,
  MirrorHost.vikingFile,
  MirrorHost.dataNodes,
  MirrorHost.uFile,
  MirrorHost.weTransfer,
  MirrorHost.unknown,
  MirrorHost.terabox,
  MirrorHost.zippyshare,
];

/// A single mirror download link inside a [DownloadItem].
class MirrorLink {
  const MirrorLink({
    required this.label,
    required this.rawUrl,
    required this.host,
    required this.support,
    required this.defaultPriority,
  });

  final String label;
  final String rawUrl;
  final MirrorHost host;
  final MirrorSupport support;
  final int defaultPriority;

  bool get isAutomaticallyDownloadable => support == MirrorSupport.supported;

  Map<String, dynamic> toJson() => {
        'label': label,
        'rawUrl': rawUrl,
        'host': host.name,
        'support': support.name,
        'defaultPriority': defaultPriority,
      };

  factory MirrorLink.fromJson(Map<String, dynamic> json) => MirrorLink(
        label: json['label'] as String? ?? '',
        rawUrl: json['rawUrl'] as String? ?? '',
        host: MirrorHost.fromName(json['host'] as String?),
        support: MirrorSupport.fromName(json['support'] as String?),
        defaultPriority: json['defaultPriority'] as int? ?? 99,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MirrorLink &&
          runtimeType == other.runtimeType &&
          rawUrl == other.rawUrl &&
          host == other.host;

  @override
  int get hashCode => Object.hash(rawUrl, host);
}
