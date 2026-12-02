import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/app_settings.dart';

/// Result of resolving duplicate file policy on disk.
class DuplicateResolution {
  const DuplicateResolution({
    required this.shouldSkip,
    required this.resolvedPath,
  });

  final bool shouldSkip;
  final String resolvedPath;
}

/// Cross-platform filename sanitizer, folder organizer, and duplicate resolver.
class FolderOrganizer {
  static final _forbiddenChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
  static final _reservedWindowsNames = {
    'CON',
    'PRN',
    'AUX',
    'NUL',
    'COM1',
    'COM2',
    'COM3',
    'COM4',
    'COM5',
    'COM6',
    'COM7',
    'COM8',
    'COM9',
    'LPT1',
    'LPT2',
    'LPT3',
    'LPT4',
    'LPT5',
    'LPT6',
    'LPT7',
    'LPT8',
    'LPT9',
  };

  /// Sanitizes a single directory or file name segment for macOS, Windows, and Linux.
  static String sanitizePathSegment(String input, {int maxLength = 120}) {
    var s = input.replaceAll(_forbiddenChars, '_');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    // Strip trailing dots and spaces (forbidden on Windows).
    s = s.replaceAll(RegExp(r'[\s.]+$'), '');
    if (s.isEmpty) {
      return 'untitled';
    }

    final dotIndex = s.lastIndexOf('.');
    final hasExt = dotIndex > 0 && dotIndex < s.length - 1;
    var stem = hasExt ? s.substring(0, dotIndex) : s;
    final ext = hasExt ? s.substring(dotIndex) : '';

    if (_reservedWindowsNames.contains(stem.toUpperCase())) {
      stem = '_$stem';
    }

    final maxStemLength = (maxLength - ext.length).clamp(8, maxLength);
    if (stem.length > maxStemLength) {
      stem = stem.substring(0, maxStemLength).replaceAll(RegExp(r'[\s.]+$'), '');
    }
    return '$stem$ext';
  }

  /// Resolves the target file path according to [mode] and clamps safe total path length.
  static String resolveTargetPath({
    required String baseDir,
    required FolderOrganizeMode mode,
    required String fileName,
    String? searchQuery,
    String? postTitle,
    int maxTotalPathLength = 240,
  }) {
    final segments = <String>[];
    final cleanQuery =
        searchQuery != null && searchQuery.trim().isNotEmpty
            ? sanitizePathSegment(searchQuery.trim(), maxLength: 60)
            : null;
    final cleanPost =
        postTitle != null && postTitle.trim().isNotEmpty
            ? sanitizePathSegment(postTitle.trim(), maxLength: 90)
            : null;

    switch (mode) {
      case FolderOrganizeMode.flat:
        break;
      case FolderOrganizeMode.byQuery:
        if (cleanQuery != null) segments.add(cleanQuery);
      case FolderOrganizeMode.byPost:
        if (cleanPost != null) segments.add(cleanPost);
      case FolderOrganizeMode.byQueryAndPost:
        if (cleanQuery != null) segments.add(cleanQuery);
        if (cleanPost != null) segments.add(cleanPost);
    }

    var safeFile = sanitizePathSegment(fileName, maxLength: 140);
    var dirPath = segments.isEmpty ? baseDir : p.joinAll([baseDir, ...segments]);
    var candidate = p.join(dirPath, safeFile);

    if (candidate.length > maxTotalPathLength) {
      final overflow = candidate.length - maxTotalPathLength;
      if (segments.isNotEmpty) {
        final last = segments.last;
        final shrunk = sanitizePathSegment(
          last,
          maxLength: (last.length - overflow).clamp(16, last.length),
        );
        segments[segments.length - 1] = shrunk;
        dirPath = p.joinAll([baseDir, ...segments]);
        candidate = p.join(dirPath, safeFile);
      }
      if (candidate.length > maxTotalPathLength) {
        final fileOverflow = candidate.length - maxTotalPathLength;
        safeFile = sanitizePathSegment(
          safeFile,
          maxLength: (safeFile.length - fileOverflow).clamp(20, safeFile.length),
        );
        candidate = p.join(dirPath, safeFile);
      }
    }

    return candidate;
  }

  /// Checks whether [targetPath] exists on disk and applies [policy].
  static DuplicateResolution resolveDuplicatePath(
    String targetPath,
    DuplicatePolicy policy, {
    bool alreadyInHistory = false,
  }) {
    final file = File(targetPath);
    final existsNonEmpty = file.existsSync() && file.lengthSync() > 0;

    if (!existsNonEmpty && !alreadyInHistory) {
      return DuplicateResolution(shouldSkip: false, resolvedPath: targetPath);
    }

    switch (policy) {
      case DuplicatePolicy.skip:
        if (existsNonEmpty || alreadyInHistory) {
          return DuplicateResolution(shouldSkip: true, resolvedPath: targetPath);
        }
        return DuplicateResolution(shouldSkip: false, resolvedPath: targetPath);
      case DuplicatePolicy.overwrite:
        return DuplicateResolution(shouldSkip: false, resolvedPath: targetPath);
      case DuplicatePolicy.rename:
        if (!existsNonEmpty) {
          return DuplicateResolution(
            shouldSkip: false,
            resolvedPath: targetPath,
          );
        }
        final dir = p.dirname(targetPath);
        final ext = p.extension(targetPath);
        final base = p.basenameWithoutExtension(targetPath);
        var counter = 1;
        while (true) {
          final nextPath = p.join(dir, '$base ($counter)$ext');
          if (!File(nextPath).existsSync()) {
            return DuplicateResolution(
              shouldSkip: false,
              resolvedPath: nextPath,
            );
          }
          counter++;
        }
    }
  }
}
