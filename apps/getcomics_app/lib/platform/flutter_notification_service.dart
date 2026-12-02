import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:getcomics_core/getcomics_core.dart';

import 'desktop_platform.dart';

/// Bridges [NotificationService] to OS native notifications (macOS/Windows/Linux)
/// and optional in-app SnackBar banners when the app is focused.
class FlutterNotificationService implements NotificationService {
  FlutterNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  int _nextId = 100;

  /// Updated by [WidgetsBindingObserver] in the root widget.
  bool isAppForeground = true;

  /// Whether OS notifications should only fire while the app is unfocused/background.
  bool notifyOnlyWhenBackground = true;

  /// Optional callback invoked when the app is foregrounded and an in-app banner is preferred.
  void Function(DownloadNotificationEvent event)? onInAppBanner;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      const settings = InitializationSettings(
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          defaultPresentAlert: true,
          defaultPresentBanner: true,
          defaultPresentList: true,
          defaultPresentSound: true,
        ),
        windows: WindowsInitializationSettings(
          appName: 'GetComics Downloader',
          appUserModelId: 'com.getcomicsdownloader.app',
          guid: 'a8e9c7d1-4f2b-4d9a-9c31-6e2b7a1f8c42',
        ),
        linux: LinuxInitializationSettings(
          defaultActionName: '열기',
        ),
      );

      await _plugin
          .initialize(
            settings: settings,
            onDidReceiveNotificationResponse: (response) {
              final payload = response.payload;
              if (payload != null && payload.isNotEmpty) {
                DesktopPlatform.openFolderInFileManager(payload);
              }
            },
          )
          .timeout(const Duration(seconds: 2));
      _initialized = true;
    } catch (_) {
      // Headless / test / ungranted environments remain safe no-ops.
    }
  }

  @override
  Future<void> notify(DownloadNotificationEvent event) async {
    await showEvent(event, forceOsNotification: false);
  }

  Future<void> showEvent(
    DownloadNotificationEvent event, {
    bool forceOsNotification = false,
  }) async {
    if (!forceOsNotification && notifyOnlyWhenBackground && isAppForeground) {
      onInAppBanner?.call(event);
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    try {
      final details = NotificationDetails(
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: event.playSound,
        ),
        linux: const LinuxNotificationDetails(),
        windows: const WindowsNotificationDetails(),
      );

      await _plugin.show(
        id: _nextId++,
        title: event.title,
        body: event.body,
        notificationDetails: details,
        payload: event.targetDirectory,
      );
    } catch (_) {
      onInAppBanner?.call(event);
    }
  }
}
