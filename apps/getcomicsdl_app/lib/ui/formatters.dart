import 'package:flutter/widgets.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:intl/intl.dart';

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

  static String formatEta(Duration? eta) {
    if (eta == null) return '';
    final secs = eta.inSeconds;
    if (secs < 60) return '$secs초 남음';
    final mins = eta.inMinutes;
    final remSecs = secs % 60;
    if (mins < 60) return '$mins분 $remSecs초 남음';
    final hours = eta.inHours;
    final remMins = mins % 60;
    return '$hours시간 $remMins분 남음';
  }

  static String formatDate(DateTime dt) => _dateFormat.format(dt.toLocal());

  static String statusLabel(DownloadTask task) {
    return switch (task.status) {
      DownloadStatus.queued => '대기 중',
      DownloadStatus.resolving =>
        '링크 확인 (${task.activeMirrorHost?.displayName ?? ""})',
      DownloadStatus.downloading =>
        '${task.activeMirrorHost?.displayName ?? "다운로드"}'
            '${task.usedSegmentedDownload ? " · ${task.activeConnections}스레드" : " · 단일"}',
      DownloadStatus.paused => '일시정지',
      DownloadStatus.completed =>
        '완료 (${task.activeMirrorHost?.displayName ?? ""})',
      DownloadStatus.skippedDuplicate => '중복 건너뜀',
      DownloadStatus.failedDmca => 'DMCA / 삭제됨',
      DownloadStatus.failedBrowserRequired => '브라우저 인증 필요',
      DownloadStatus.failedRetryable => '실패 (재시도 가능)',
      DownloadStatus.cancelled => '취소됨',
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
