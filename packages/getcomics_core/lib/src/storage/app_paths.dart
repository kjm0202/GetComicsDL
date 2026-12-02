import 'dart:io';

import 'package:path/path.dart' as p;

/// Computes platform-standard data and download directories without Flutter dependency.
class AppPaths {
  static String defaultStateDirectory() {
    if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? Directory.current.path;
      return p.join(home, 'Library', 'Application Support', 'getcomics_downloader');
    }
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ??
          Platform.environment['USERPROFILE'] ??
          Directory.current.path;
      return p.join(appData, 'getcomics_downloader');
    }
    final xdgData = Platform.environment['XDG_DATA_HOME'];
    if (xdgData != null && xdgData.isNotEmpty) {
      return p.join(xdgData, 'getcomics_downloader');
    }
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return p.join(home, '.local', 'share', 'getcomics_downloader');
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
