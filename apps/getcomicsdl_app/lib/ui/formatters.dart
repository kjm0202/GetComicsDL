import 'package:flutter/widgets.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'platform_style.dart';

class UiFormatters {
  static final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  static String formatBytes(int? bytes) {
    if (bytes == null || bytes < 0) return '-';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String formatSpeed(double bytesPerSecond) {
    if (bytesPerSecond <= 1) return '0 B/s';
    return '${formatBytes(bytesPerSecond.round())}/s';
  }

  static String formatEta(Duration? eta, AppLocalizations l10n) {
    if (eta == null) return '';
    final secs = eta.inSeconds;
    if (secs < 60) return l10n.etaSeconds(secs);
    final mins = eta.inMinutes;
    final remSecs = secs % 60;
    if (mins < 60) return l10n.etaMinutesSeconds(mins, remSecs);
    final hours = eta.inHours;
    final remMins = mins % 60;
    return l10n.etaHoursMinutes(hours, remMins);
  }

  static String formatDate(DateTime dt) => _dateFormat.format(dt.toLocal());

  static String statusLabel(DownloadTask task, AppLocalizations l10n) {
    final hostName = task.activeMirrorHost?.displayName;
    return switch (task.status) {
      DownloadStatus.queued => l10n.statusQueued,
      DownloadStatus.resolving => l10n.statusResolving(hostName ?? ''),
      DownloadStatus.downloading => task.usedSegmentedDownload
          ? l10n.statusDownloadingSegmented(
              hostName ?? l10n.statusDownloadingFallback,
              task.activeConnections,
            )
          : l10n.statusDownloadingSingle(
              hostName ?? l10n.statusDownloadingFallback,
            ),
      DownloadStatus.paused => l10n.statusPaused,
      DownloadStatus.completed => l10n.statusCompleted(hostName ?? ''),
      DownloadStatus.skippedDuplicate => l10n.statusSkippedDuplicate,
      DownloadStatus.failedDmca => l10n.statusFailedDmca,
      DownloadStatus.failedBrowserRequired => l10n.statusFailedBrowserRequired,
      DownloadStatus.failedRetryable => l10n.statusFailedRetryable,
      DownloadStatus.cancelled => l10n.statusCancelled,
    };
  }

  static Color statusColor(DownloadStatus status, AdaptivePalette palette) {
    return switch (status) {
      DownloadStatus.downloading || DownloadStatus.resolving => palette.primary,
      DownloadStatus.queued => palette.textSecondary,
      DownloadStatus.paused => palette.warning,
      DownloadStatus.completed => palette.success,
      DownloadStatus.skippedDuplicate => const Color(0xFF00897B),
      DownloadStatus.failedDmca => palette.error,
      DownloadStatus.failedBrowserRequired => palette.warning,
      DownloadStatus.failedRetryable => palette.error,
      DownloadStatus.cancelled => palette.textSecondary,
    };
  }
}
