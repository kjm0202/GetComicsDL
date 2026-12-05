import 'dart:io';

import 'package:auto_updater/auto_updater.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:winsparkle/winsparkle.dart';
import 'package:window_manager/window_manager.dart';

const _feedBase = String.fromEnvironment('UPDATE_FEED_BASE');

typedef UpdatePreferences = ({bool checks, bool? downloads});

// This channel observes the same host bundle preferences as the Sparkle plugin.
const sparkleSettingsChannel = MethodChannel(
  'kr.ven0m.getcomicsdl/update-settings',
);

class DesktopUpdates {
  bool get isAppImage =>
      Platform.isLinux &&
      Platform.environment.containsKey('GETCOMICSDL_IMAGE_ID') &&
      Platform.environment['APPDIR'] != null;

  bool get available =>
      isAppImage ||
      (_feedBase.isNotEmpty && (Platform.isMacOS || Platform.isWindows));

  Future<void>? _initializing;
  late final _windows = loadWinSparkle();
  String get _helper => "${Platform.environment['APPDIR']}/update/update.py";

  Future<void> initialize(Future<void> Function() pauseDownloads) async {
    if (!available || isAppImage) return;
    _initializing ??= _initializeNative(pauseDownloads);
    try {
      await _initializing;
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  _WindowsUpdateListener? _listener;

  Future<void> _initializeNative(Future<void> Function() pauseDownloads) async {
    if (Platform.isWindows && _listener == null) {
      _listener = _WindowsUpdateListener(pauseDownloads);
      autoUpdater.addListener(_listener!);
    }
    // Both native updaters start their permission-aware scheduler here.
    await autoUpdater.setFeedURL(
      '$_feedBase/appcast-${Platform.operatingSystem}.xml',
    );
  }

  Future<UpdatePreferences> readNativePreferences() async {
    if (Platform.isWindows) {
      return (
        checks: _windows.win_sparkle_get_automatic_check_for_updates() != 0,
        downloads: null,
      );
    }
    final values = await sparkleSettingsChannel.invokeMapMethod<String, bool>(
      'read',
    );
    return (checks: values!['checks']!, downloads: values['downloads']!);
  }

  Future<void> setNativeChecks(bool enabled) async {
    if (Platform.isWindows) {
      _windows.win_sparkle_set_automatic_check_for_updates(enabled ? 1 : 0);
    } else {
      await sparkleSettingsChannel.invokeMethod<void>('setChecks', enabled);
    }
  }

  Future<void> setDownloads(bool enabled) =>
      sparkleSettingsChannel.invokeMethod<void>('setDownloads', enabled);

  Future<String?> check() async {
    if (!isAppImage) {
      await autoUpdater.checkForUpdates();
      return null;
    }
    final result = await Process.run('python3', [_helper, 'check']);
    if (result.exitCode != 0) {
      throw ProcessException(
        'AppImage update check',
        [],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    final version = result.stdout.toString().trim();
    return version.isEmpty ? null : version;
  }

  Future<void> installAppImage(String version) async {
    final result = await Process.run('python3', [_helper, 'install', version]);
    if (result.exitCode != 0) {
      throw ProcessException(
        'AppImage update',
        [],
        result.stderr.toString(),
        result.exitCode,
      );
    }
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
