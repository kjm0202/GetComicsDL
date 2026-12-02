import 'dart:io';

/// Payload emitted when a download or queue batch completes.
class DownloadNotificationEvent {
  const DownloadNotificationEvent({
    required this.title,
    required this.body,
    this.targetDirectory,
    this.isBatchSummary = true,
    this.hasFailures = false,
    this.playSound = true,
  });

  final String title;
  final String body;
  final String? targetDirectory;
  final bool isBatchSummary;
  final bool hasFailures;
  final bool playSound;
}

/// Platform-agnostic notification service injected into [DownloadManager].
abstract interface class NotificationService {
  Future<void> notify(DownloadNotificationEvent event);
}

/// Silent no-op notification service for tests or `--no-notify`.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> notify(DownloadNotificationEvent event) async {}
}

/// Native OS notification service for CLI processes (macOS/Windows/Linux).
class ProcessOsNotificationService implements NotificationService {
  const ProcessOsNotificationService({this.terminalBell = false});

  final bool terminalBell;

  @override
  Future<void> notify(DownloadNotificationEvent event) async {
    if (terminalBell) {
      stdout.write('\x07');
    }
    try {
      if (Platform.isMacOS) {
        final escapedTitle = _escapeAppleScript(event.title);
        final escapedBody = _escapeAppleScript(event.body);
        final soundClause = event.playSound ? ' sound name "Glass"' : '';
        final script =
            'display notification "$escapedBody" with title "$escapedTitle"$soundClause';
        await Process.run('osascript', ['-e', script]);
      } else if (Platform.isLinux) {
        await Process.run('notify-send', [event.title, event.body]);
      } else if (Platform.isWindows) {
        final titleXml = _escapeXml(event.title);
        final bodyXml = _escapeXml(event.body);
        final psScript = '''
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
\$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
\$xml.LoadXml('<toast><visual><binding template="ToastText02"><text id="1">$titleXml</text><text id="2">$bodyXml</text></binding></visual></toast>')
\$toast = [Windows.UI.Notifications.ToastNotification]::new(\$xml)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('GetComics Downloader').Show(\$toast)
''';
        await Process.run(
          'powershell',
          ['-NoProfile', '-NonInteractive', '-Command', psScript],
        );
      }
    } catch (_) {
      // OS notification delivery is best-effort and must never fail downloads.
    }
  }

  static String _escapeAppleScript(String input) => input
      .replaceAll('\\', '\\\\')
      .replaceAll('"', '\\"')
      .replaceAll('\n', ' ');

  static String _escapeXml(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
