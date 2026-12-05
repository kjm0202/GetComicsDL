import 'mirror_link.dart';

/// How downloaded files are organized into folders.
enum FolderOrganizeMode {
  flat,
  byQuery,
  byPost,
  byQueryAndPost;

  String get displayName => switch (this) {
        FolderOrganizeMode.flat => '단일 폴더',
        FolderOrganizeMode.byQuery => '검색어별 폴더',
        FolderOrganizeMode.byPost => '게시물별 폴더',
        FolderOrganizeMode.byQueryAndPost => '검색어/게시물별 폴더',
      };

  static FolderOrganizeMode fromName(String? value) {
    for (final m in FolderOrganizeMode.values) {
      if (m.name == value) return m;
    }
    return FolderOrganizeMode.byPost;
  }
}

/// How to handle an already-downloaded or existing file on disk.
enum DuplicatePolicy {
  skip,
  overwrite,
  rename;

  String get displayName => switch (this) {
        DuplicatePolicy.skip => '건너뛰기',
        DuplicatePolicy.overwrite => '덮어쓰기',
        DuplicatePolicy.rename => '번호 붙여 저장',
      };

  static DuplicatePolicy fromName(String? value) {
    for (final p in DuplicatePolicy.values) {
      if (p.name == value) return p;
    }
    return DuplicatePolicy.skip;
  }
}

/// OS notification frequency mode.
enum NotificationMode {
  batchSummary,
  perFile,
  off;

  String get displayName => switch (this) {
        NotificationMode.batchSummary => '전체 큐 완료 시 요약 알림',
        NotificationMode.perFile => '파일 완료마다 개별 알림',
        NotificationMode.off => '알림 끄기',
      };

  static NotificationMode fromName(String? value) {
    for (final n in NotificationMode.values) {
      if (n.name == value) return n;
    }
    return NotificationMode.batchSummary;
  }
}

/// Global application & downloader settings shared across GUI and CLI.
class AppSettings {
  const AppSettings({
    required this.downloadDirectory,
    this.organizeMode = FolderOrganizeMode.byPost,
    this.duplicatePolicy = DuplicatePolicy.skip,
    this.maxConcurrentFiles = 3,
    this.segmentsPerFile = 4,
    this.minSegmentedBytes = 10 * 1024 * 1024,
    this.maxTotalConnections = 12,
    this.mirrorPriorityOrder = defaultMirrorPriorityOrder,
    this.autoResumeOnStartup = false,
    this.notificationMode = NotificationMode.batchSummary,
    this.notifyOnFailure = true,
    this.notifyOnlyWhenBackground = true,
    this.notificationSound = true,
    this.checkForAppImageUpdates = true,
    this.languageCode,
  });

  final String downloadDirectory;
  final FolderOrganizeMode organizeMode;
  final DuplicatePolicy duplicatePolicy;
  final int maxConcurrentFiles;
  final int segmentsPerFile;
  final int minSegmentedBytes;
  final int maxTotalConnections;
  final List<MirrorHost> mirrorPriorityOrder;
  final bool autoResumeOnStartup;
  final NotificationMode notificationMode;
  final bool notifyOnFailure;
  final bool notifyOnlyWhenBackground;
  final bool notificationSound;
  final bool checkForAppImageUpdates;

  /// Preferred language code (`'en'`, `'ko'`), or `null` to follow OS locale (English fallback).
  final String? languageCode;

  AppSettings copyWith({
    String? downloadDirectory,
    FolderOrganizeMode? organizeMode,
    DuplicatePolicy? duplicatePolicy,
    int? maxConcurrentFiles,
    int? segmentsPerFile,
    int? minSegmentedBytes,
    int? maxTotalConnections,
    List<MirrorHost>? mirrorPriorityOrder,
    bool? autoResumeOnStartup,
    NotificationMode? notificationMode,
    bool? notifyOnFailure,
    bool? notifyOnlyWhenBackground,
    bool? notificationSound,
    bool? checkForAppImageUpdates,
    String? languageCode,
    bool clearLanguageCode = false,
  }) =>
      AppSettings(
        downloadDirectory: downloadDirectory ?? this.downloadDirectory,
        organizeMode: organizeMode ?? this.organizeMode,
        duplicatePolicy: duplicatePolicy ?? this.duplicatePolicy,
        maxConcurrentFiles:
            (maxConcurrentFiles ?? this.maxConcurrentFiles).clamp(1, 6),
        segmentsPerFile: (segmentsPerFile ?? this.segmentsPerFile).clamp(1, 8),
        minSegmentedBytes: minSegmentedBytes ?? this.minSegmentedBytes,
        maxTotalConnections:
            (maxTotalConnections ?? this.maxTotalConnections).clamp(1, 32),
        mirrorPriorityOrder: mirrorPriorityOrder ?? this.mirrorPriorityOrder,
        autoResumeOnStartup: autoResumeOnStartup ?? this.autoResumeOnStartup,
        notificationMode: notificationMode ?? this.notificationMode,
        notifyOnFailure: notifyOnFailure ?? this.notifyOnFailure,
        notifyOnlyWhenBackground:
            notifyOnlyWhenBackground ?? this.notifyOnlyWhenBackground,
        notificationSound: notificationSound ?? this.notificationSound,
        checkForAppImageUpdates: checkForAppImageUpdates ?? this.checkForAppImageUpdates,
        languageCode:
            clearLanguageCode ? null : (languageCode ?? this.languageCode),
      );

  Map<String, dynamic> toJson() => {
        'downloadDirectory': downloadDirectory,
        'organizeMode': organizeMode.name,
        'duplicatePolicy': duplicatePolicy.name,
        'maxConcurrentFiles': maxConcurrentFiles,
        'segmentsPerFile': segmentsPerFile,
        'minSegmentedBytes': minSegmentedBytes,
        'maxTotalConnections': maxTotalConnections,
        'mirrorPriorityOrder':
            mirrorPriorityOrder.map((h) => h.name).toList(),
        'autoResumeOnStartup': autoResumeOnStartup,
        'notificationMode': notificationMode.name,
        'notifyOnFailure': notifyOnFailure,
        'notifyOnlyWhenBackground': notifyOnlyWhenBackground,
        'notificationSound': notificationSound,
        'checkForAppImageUpdates': checkForAppImageUpdates,
        'languageCode': languageCode,
      };

  factory AppSettings.fromJson(
    Map<String, dynamic> json, {
    required String fallbackDownloadDir,
  }) {
    final parsedPriority =
        (json['mirrorPriorityOrder'] as List<dynamic>? ?? const [])
            .map((e) => MirrorHost.fromName(e as String?))
            .toList();
    // Ensure any newly added MirrorHost values remain in the priority list.
    final normalizedPriority = <MirrorHost>[
      ...parsedPriority.where((h) => h != MirrorHost.unknown),
      for (final h in defaultMirrorPriorityOrder)
        if (!parsedPriority.contains(h)) h,
    ];

    final rawLang = (json['languageCode'] as String?)?.trim();
    final languageCode =
        (rawLang != null && rawLang.isNotEmpty) ? rawLang : null;

    return AppSettings(
      downloadDirectory:
          (json['downloadDirectory'] as String?)?.isNotEmpty == true
              ? json['downloadDirectory'] as String
              : fallbackDownloadDir,
      organizeMode:
          FolderOrganizeMode.fromName(json['organizeMode'] as String?),
      duplicatePolicy:
          DuplicatePolicy.fromName(json['duplicatePolicy'] as String?),
      maxConcurrentFiles:
          (json['maxConcurrentFiles'] as int? ?? 3).clamp(1, 6),
      segmentsPerFile: (json['segmentsPerFile'] as int? ?? 4).clamp(1, 8),
      minSegmentedBytes:
          json['minSegmentedBytes'] as int? ?? (10 * 1024 * 1024),
      maxTotalConnections:
          (json['maxTotalConnections'] as int? ?? 12).clamp(1, 32),
      mirrorPriorityOrder: normalizedPriority.isEmpty
          ? defaultMirrorPriorityOrder
          : normalizedPriority,
      autoResumeOnStartup: json['autoResumeOnStartup'] as bool? ?? false,
      notificationMode:
          NotificationMode.fromName(json['notificationMode'] as String?),
      notifyOnFailure: json['notifyOnFailure'] as bool? ?? true,
      notifyOnlyWhenBackground:
          json['notifyOnlyWhenBackground'] as bool? ?? true,
      notificationSound: json['notificationSound'] as bool? ?? true,
      checkForAppImageUpdates: json['checkForAppImageUpdates'] as bool? ?? true,
      languageCode: languageCode,
    );
  }
}
