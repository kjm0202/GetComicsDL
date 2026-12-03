import 'dart:io';

import 'package:getcomics_core/getcomics_core.dart';

export 'batch_cli_renderer.dart';

/// Shared formatting and progress rendering helpers for CLI commands.
class CliRenderer {
  static String formatBytes(int? bytes) {
    if (bytes == null || bytes < 0) return '-';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String formatSpeed(double bytesPerSec) {
    if (bytesPerSec <= 0) return '0 B/s';
    return '${formatBytes(bytesPerSec.round())}/s';
  }

  static void printPostsTable(
    List<ComicPost> posts, {
    required Set<String> completedItemKeys,
    int startNumber = 1,
  }) {
    if (posts.isEmpty) {
      stdout.writeln('검색 결과가 없습니다.');
      return;
    }
    for (var i = 0; i < posts.length; i++) {
      final post = posts[i];
      final num = startNumber + i;
      final doneCount =
          post.items.where((it) => completedItemKeys.contains(it.itemKey)).length;
      final doneBadge = doneCount > 0
          ? (doneCount == post.items.length
              ? ' [완료]'
              : ' [일부완료 $doneCount/${post.items.length}]')
          : '';
      final hosts = post.availableHosts.map((h) => h.displayName).join(', ');
      final size = post.sizeLabel ?? '-';
      final year = post.year ?? '-';
      stdout.writeln(
        '[$num] (ID:${post.id}) ${post.title}$doneBadge',
      );
      stdout.writeln(
        '    연도: $year | 용량: $size | 파일: ${post.items.length}개 | 미러: ${hosts.isEmpty ? '없음' : hosts}',
      );
    }
  }

  static void printPostItems(
    ComicPost post, {
    required Set<String> completedItemKeys,
    int? postNumber,
  }) {
    final prefix = postNumber != null ? '$postNumber.' : '';
    stdout.writeln('--- ${post.title} (ID: ${post.id}) ---');
    for (var i = 0; i < post.items.length; i++) {
      final item = post.items[i];
      final done = completedItemKeys.contains(item.itemKey) ? ' [완료]' : '';
      final mirrorDesc = item.mirrors.map((m) {
        final tag = switch (m.support) {
          MirrorSupport.supported => 'OK',
          MirrorSupport.requiresLogin => 'LOGIN',
          MirrorSupport.deadHost => 'DEAD',
          MirrorSupport.unsupported => 'EXT',
        };
        return '${m.host.displayName}($tag)';
      }).join(' | ');
      stdout.writeln(
        '  [$prefix${i + 1}] ${item.label} (${item.sizeLabel ?? '-'}) $done',
      );
      stdout.writeln('       $mirrorDesc');
    }
  }

  static String renderTaskLine(DownloadTask task) {
    final name = task.resolvedFileName ?? task.itemLabel;
    final statusTag = switch (task.status) {
      DownloadStatus.queued => '대기중',
      DownloadStatus.resolving =>
        '링크확인(${task.activeMirrorHost?.displayName ?? ""})',
      DownloadStatus.downloading =>
        '다운중(${task.activeMirrorHost?.displayName ?? ""}'
            '${task.usedSegmentedDownload ? "·${task.activeConnections}스레드" : ""})',
      DownloadStatus.paused => '일시정지',
      DownloadStatus.completed => '완료',
      DownloadStatus.skippedDuplicate => '중복건너뜀',
      DownloadStatus.failedDmca => 'DMCA/삭제됨',
      DownloadStatus.failedBrowserRequired => '브라우저필요',
      DownloadStatus.failedRetryable => '실패(재시도가능)',
      DownloadStatus.cancelled => '취소됨',
    };
    final pct = task.progress != null
        ? '${(task.progress! * 100).toStringAsFixed(1)}%'
        : '-';
    final speed = task.status == DownloadStatus.downloading
        ? ' @ ${formatSpeed(task.bytesPerSecond)}'
        : '';
    return '[$statusTag] $name | $pct (${formatBytes(task.downloadedBytes)}/${formatBytes(task.totalBytes)})$speed';
  }
}

/// Helper to execute a download batch with TTY progress output and SIGINT pause safety.
Future<int> runDownloadBatch({
  required DownloadManager manager,
  required List<DownloadTask> initialTasks,
}) async {
  if (initialTasks.isEmpty) {
    stdout.writeln('다운로드할 새 항목이 없습니다.');
    return 0;
  }

  final targetIds = {for (final t in initialTasks) t.id};
  final isTty = stdout.hasTerminal;
  var lastLines = 0;

  void render(List<DownloadTask> allTasks) {
    final relevant = allTasks.where((t) => targetIds.contains(t.id)).toList();
    if (isTty) {
      if (lastLines > 0) {
        stdout.write('\x1B[${lastLines}A\x1B[J');
      }
      final lines = relevant.map(CliRenderer.renderTaskLine).toList();
      for (final line in lines) {
        stdout.writeln(line);
      }
      lastLines = lines.length;
    } else {
      for (final t in relevant) {
        if (t.status.isTerminal) {
          stdout.writeln(CliRenderer.renderTaskLine(t));
        }
      }
    }
  }

  var interrupted = false;
  final sigSub = ProcessSignal.sigint.watch().listen((_) async {
    if (interrupted) return;
    interrupted = true;
    stdout.writeln('\n중단 요청 감지 — 진행 중인 다운로드를 일시정지하고 상태를 저장합니다...');
    await manager.pauseAll();
  });

  final sub = manager.tasksStream.listen((tasks) {
    if (isTty) render(tasks);
  });

  try {
    // Wait until all target tasks leave active state.
    await for (final tasks in manager.tasksStream) {
      final relevant = tasks.where((t) => targetIds.contains(t.id)).toList();
      final anyActive = relevant.any((t) => t.status.isActive);
      if (!anyActive) {
        if (!isTty) {
          for (final t in relevant) {
            stdout.writeln(CliRenderer.renderTaskLine(t));
          }
        } else {
          render(tasks);
        }
        break;
      }
    }
  } finally {
    await sub.cancel();
    await sigSub.cancel();
  }

  final finalTasks =
      manager.tasks.where((t) => targetIds.contains(t.id)).toList();
  final ok = finalTasks.where((t) => t.status == DownloadStatus.completed).length;
  final skipped = finalTasks
      .where((t) => t.status == DownloadStatus.skippedDuplicate)
      .length;
  final failed = finalTasks.where((t) => t.status.isFailed).toList();

  stdout.writeln(
    '\n요약: 완료 $ok개 | 중복 건너뜀 $skipped개 | 실패/DMCA ${failed.length}개',
  );
  for (final f in failed) {
    stdout.writeln('  - [실패: ${f.status.name}] ${f.itemLabel}: ${f.errorSummary}');
    for (final a in f.attempts) {
      stdout.writeln(
        '      * ${a.host.displayName}: ${a.reason.name} (${a.message})',
      );
    }
  }
  return (failed.isNotEmpty || interrupted) ? 1 : 0;
}
