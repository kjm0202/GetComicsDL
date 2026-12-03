import 'dart:io';

import 'package:path/path.dart' as p;

/// Computes platform-standard data and download directories without Flutter dependency.
class AppPaths {
  static String defaultStateDirectory() {
    final parent = _stateParentDirectory();
    final directory = Directory(p.join(parent, 'GetComicsDL'));
    if (!directory.existsSync()) {
      // Keep settings, download history and queued tasks from earlier versions.
      final legacy = Directory(p.join(parent, 'getcomics_downloader'));
      if (legacy.existsSync()) {
        try {
          legacy.renameSync(directory.path);
        } on FileSystemException {
          // Another app or CLI process may have completed the same migration.
          if (!directory.existsSync()) rethrow;
        }
      }
    }
    return directory.path;
  }

  static String _stateParentDirectory() {
    if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? Directory.current.path;
      return p.join(home, 'Library', 'Application Support');
    }
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ??
          Platform.environment['USERPROFILE'] ??
          Directory.current.path;
      return appData;
    }
    final xdgData = Platform.environment['XDG_DATA_HOME'];
    if (xdgData != null && xdgData.isNotEmpty) {
      return xdgData;
    }
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return p.join(home, '.local', 'share');
  }

  static String defaultDownloadDirectory() {
    if (Platform.isWindows) {
      final userProfile =
          Platform.environment['USERPROFILE'] ?? Directory.current.path;
      return p.join(userProfile, 'Downloads', 'GetComics');
    }
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return p.join(home, 'Downloads', 'GetComics');
  }
}
