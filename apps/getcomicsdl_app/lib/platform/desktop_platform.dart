import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

/// Desktop OS integration helpers (folder picker, file manager reveal, URL open).
class DesktopPlatform {
  static Future<String?> pickDownloadDirectory({
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    return getDirectoryPath(
      initialDirectory: initialDirectory,
      confirmButtonText: confirmButtonText,
    );
  }

  static Future<void> openFolderInFileManager(String path) async {
    try {
      final isFile = File(path).existsSync();
      final dirPath = isFile ? p.dirname(path) : path;
      if (!Directory(dirPath).existsSync()) return;

      if (Platform.isMacOS) {
        if (isFile) {
          await Process.run('open', ['-R', path]);
        } else {
          await Process.run('open', [dirPath]);
        }
      } else if (Platform.isWindows) {
        if (isFile) {
          await Process.run('explorer', ['/select,$path']);
        } else {
          await Process.run('explorer', [dirPath]);
        }
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [dirPath]);
      }
    } catch (_) {}
  }

  static Future<void> openExternalUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
