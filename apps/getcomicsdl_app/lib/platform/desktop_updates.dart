import 'dart:io';

import 'package:auto_updater/auto_updater.dart';
import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';

const _feedBase = String.fromEnvironment('UPDATE_FEED_BASE');

bool get desktopUpdatesEnabled =>
    _feedBase.isNotEmpty && (Platform.isMacOS || Platform.isWindows);

Future<void> startDesktopUpdates(Future<void> Function() pauseDownloads) async {
  if (!desktopUpdatesEnabled) return;
  if (Platform.isWindows) {
    autoUpdater.addListener(_WindowsUpdateListener(pauseDownloads));
  }
  try {
    await autoUpdater.setFeedURL(
      '$_feedBase/appcast-${Platform.operatingSystem}.xml',
    );
    await autoUpdater.checkForUpdates(inBackground: true);
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}

class _WindowsUpdateListener implements UpdaterListener {
  _WindowsUpdateListener(this.pauseDownloads);

  final Future<void> Function() pauseDownloads;

  @override
  Future<void> onUpdaterBeforeQuitForUpdate(AppcastItem? item) async {
    await pauseDownloads();
    await windowManager.destroy();
  }

  @override
  void onUpdaterError(UpdaterError? error) => debugPrint('WinSparkle: $error');
  @override
  void onUpdaterCheckingForUpdate(Appcast? appcast) {}
  @override
  void onUpdaterUpdateAvailable(AppcastItem? item) {}
  @override
  void onUpdaterUpdateNotAvailable(UpdaterError? error) {}
  @override
  void onUpdaterUpdateDownloaded(AppcastItem? item) {}
}
