import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:getcomics_core/getcomics_core.dart';

/// Lightweight CLI view of a [DownloadTask] used by [BatchCliDashboard].
final class BatchCliTask {
  const BatchCliTask({
    required this.id,
    required this.title,
    required this.status,
    this.receivedBytes = 0,
    this.totalBytes,
    this.bytesPerSecond = 0,
    this.errorMessage,
  });

  factory BatchCliTask.fromDownloadTask(DownloadTask task) => BatchCliTask(
        id: task.id,
        title: task.resolvedFileName ?? task.itemLabel,
        status: task.status,
        receivedBytes: task.downloadedBytes,
        totalBytes: task.totalBytes,
        bytesPerSecond: task.bytesPerSecond,
        errorMessage: task.errorSummary,
      );

  final String id;
  final String title;
  final DownloadStatus status;
  final int receivedBytes;
  final int? totalBytes;
  final double bytesPerSecond;
  final String? errorMessage;
}

typedef BatchCliRun = Future<BatchDownloadProgress> Function(
  BatchDownloadConfig config, {
  BatchCancelToken? cancelToken,
  void Function(BatchDownloadProgress)? onProgress,
  bool waitForDownloads,
});

final class BatchCliCounts {
  const BatchCliCounts({
    required this.total,
    required this.completed,
    required this.active,
    required this.queued,
    required this.duplicates,
    required this.failed,
    required this.paused,
    required this.cancelled,
    required this.missing,
    required this.bytesPerSecond,
  });

  final int total;
  final int completed;
  final int active;
  final int queued;
  final int duplicates;
  final int failed;
  final int paused;
  final int cancelled;
  final int missing;
  final double bytesPerSecond;

  bool get isSettled => active == 0 && queued == 0 && missing == 0;
  bool get hasFailures =>
      failed > 0 || paused > 0 || cancelled > 0 || missing > 0;
}

/// Bounded display (<= 16 lines) of only the tasks enqueued by this batch.
/// Terminal events are retained even if the manager removes completed tasks
/// from a later snapshot.
final class BatchCliDashboard {
  BatchCliDashboard({
    required this.output,
    required this.tty,
    int columns = 80,
    int maxLines = 16,
  })  : columns = math.max(1, columns),
        maxLines = maxLines.clamp(1, 16);

  final StringSink output;
  final bool tty;
  final int columns;
  final int maxLines;

  final Map<String, BatchCliTask> _observed = {};
  final List<String> _recent = [];
  int _paintedLines = 0;
  int _lastPagesFetched = 0;
  int _lastPageErrors = 0;
  BatchPhase? _lastPhase;

  BatchCliCounts update(
    BatchDownloadProgress progress,
    Iterable<BatchCliTask> snapshot, {
    BatchPhase? phaseOverride,
  }) {
    final ids = progress.enqueuedTaskIds.toSet();
    final phase = phaseOverride ?? progress.phase;
    final newEvents = <String>[];
    final visible = <String>{};

    for (final task in snapshot) {
      if (!ids.contains(task.id)) continue;
      visible.add(task.id);
      final previous = _observed[task.id];
      _observed[task.id] = task;
      if (task.status != previous?.status && task.status.isTerminal) {
        final detail = task.errorMessage;
        final event = '${_statusLabel(task.status)} | ${_clean(task.title)}'
            '${detail == null || detail.isEmpty ? '' : ' | ${_clean(detail)}'}';
        _recent.add(event);
        if (_recent.length > 4) _recent.removeAt(0);
        newEvents.add(event);
      }
    }

    _observed.removeWhere(
      (id, task) =>
          !ids.contains(id) ||
          (!visible.contains(id) && !task.status.isTerminal),
    );
    final tasks = <BatchCliTask>[
      for (final id in ids)
        if (_observed.containsKey(id)) _observed[id]!,
    ];
    final counts = _count(ids.length, tasks);
    final active = tasks.where(
      (task) =>
          task.status == DownloadStatus.downloading ||
          task.status == DownloadStatus.resolving,
    );
    final skipped = progress.skippedCompletedFiles +
        progress.skippedUnsupportedFiles +
        progress.skippedDuplicateInBatchFiles;
    final pageTotal = _pageTotal(progress.totalPages);
    final header =
        '배치 ${_phaseLabel(phase)} | ${progress.currentPage}/$pageTotal 페이지'
        ' | 발견 ${progress.discoveredPosts}게시물/${progress.discoveredFiles}파일'
        ' | 건너뜀 $skipped';
    final countLine =
        '완료 ${counts.completed}/${counts.total} | 진행중 ${counts.active}'
        ' | 대기 ${counts.queued} | 중복 ${counts.duplicates} | 실패 ${counts.failed}'
        ' | 속도 ${_speed(counts.bytesPerSecond)}';
    final secondary = '일시정지 ${counts.paused} | 취소 ${counts.cancelled}'
        ' | 미확인 ${counts.missing} | 페이지 오류 ${progress.pageErrors.length}';

    if (tty) {
      final lines = <String>[
        header,
        countLine,
        secondary,
        for (final task in active.take(6)) _activeLine(task),
        if (_recent.isNotEmpty) '최근 다운로드 결과',
        for (final event in _recent) '  $event',
        if (phase == BatchPhase.crawling || phase == BatchPhase.draining)
          'Ctrl+C: 검색 중단 및 다운로드 일시정지',
      ];
      _paint(lines.take(maxLines).toList());
    } else {
      if (_lastPhase != phase) output.writeln(header);
      if (progress.pagesFetched > _lastPagesFetched) {
        output.writeln(
          '[검색] ${progress.currentPage}/$pageTotal 페이지'
          ' | 누적 ${progress.pagesFetched}페이지'
          ' | 발견 ${progress.discoveredPosts}게시물/${progress.discoveredFiles}파일'
          ' | 등록 ${progress.enqueuedFiles} | 건너뜀 $skipped',
        );
      }
      for (final error in progress.pageErrors.skip(_lastPageErrors)) {
        output.writeln('[검색 오류] ${error.page}페이지: ${_clean(error.message)}');
      }
      for (final event in newEvents) {
        output.writeln('[다운로드] $event');
      }
      if (_lastPhase != phase &&
          phase != BatchPhase.crawling &&
          phase != BatchPhase.draining) {
        output.writeln(countLine);
        output.writeln(secondary);
      }
    }
    _lastPhase = phase;
    _lastPagesFetched = progress.pagesFetched;
    _lastPageErrors = progress.pageErrors.length;
    return counts;
  }

  void _paint(List<String> lines) {
    if (_paintedLines > 0) output.write('\x1b[${_paintedLines}A\r');
    final rows = math.max(_paintedLines, lines.length);
    for (var i = 0; i < rows; i++) {
      output.write('\r\x1b[2K');
      if (i < lines.length) {
        output.write(_clip(lines[i], math.max(0, columns - 1)));
      }
      output.write('\r\n');
    }
    if (rows > lines.length) {
      output.write('\x1b[${rows - lines.length}A\r');
    }
    _paintedLines = lines.length;
  }
}

/// Runs the crawl first, then drains only the task IDs from this batch.
/// The CLI owns the drain so pausing downloads on SIGINT exits cleanly (130)
/// while preserving resumable queued/paused tasks.
Future<int> runBatchDownloadCli({
  required BatchDownloadConfig config,
  required BatchCliRun runBatch,
  required Iterable<BatchCliTask> Function() taskSnapshot,
  required FutureOr<void> Function() pauseAll,
  bool bell = false,
  StringSink? output,
  bool? tty,
  int? columns,
  int? terminalLines,
  Stream<void>? interrupts,
  Duration refreshInterval = const Duration(milliseconds: 250),
  Duration missingTaskTimeout = const Duration(seconds: 5),
}) async {
  final sink = output ?? stdout;
  final useTty = tty ??
      (identical(sink, stdout) &&
          stdout.hasTerminal &&
          stdout.supportsAnsiEscapes);
  final width =
      columns ?? (useTty && stdout.hasTerminal ? stdout.terminalColumns : 80);
  final height = terminalLines ??
      (useTty && stdout.hasTerminal ? stdout.terminalLines : 17);
  final dashboard = BatchCliDashboard(
    output: sink,
    tty: useTty,
    columns: width,
    maxLines: math.min(16, math.max(1, height - 1)),
  );
  final token = BatchCancelToken();
  final stopSignal = Completer<void>();
  BatchDownloadProgress? progress;
  BatchCliCounts? counts;
  BatchPhase? phaseOverride;
  Object? monitorError;
  Object? runError;
  Object? pauseError;
  var interrupted = false;
  Future<void>? pauseOperation;

  Future<void> attemptPause() async {
    try {
      await pauseAll();
    } catch (error) {
      pauseError = error;
    }
  }

  void refresh() {
    final current = progress;
    if (current == null || monitorError != null) return;
    try {
      counts = dashboard.update(
        current,
        config.dryRun ? const <BatchCliTask>[] : taskSnapshot(),
        phaseOverride: phaseOverride,
      );
    } catch (error) {
      monitorError = error;
      token.stopCrawling();
      if (!stopSignal.isCompleted) stopSignal.complete();
    }
  }

  Stream<void> signalStream() {
    if (interrupts != null) return interrupts;
    try {
      return ProcessSignal.sigint.watch().map<void>((_) {});
    } on UnsupportedError {
      return const Stream<void>.empty();
    }
  }

  final subscription = signalStream().listen((_) {
    if (interrupted) return;
    interrupted = true;
    token.stopCrawling();
    if (!stopSignal.isCompleted) stopSignal.complete();
    if (!config.dryRun) pauseOperation = attemptPause();
  });
  final ticker = Timer.periodic(refreshInterval, (_) => refresh());

  try {
    progress = await runBatch(
      config,
      cancelToken: token,
      onProgress: (value) {
        progress = value;
        if (value.phase == BatchPhase.completed &&
            !config.dryRun &&
            value.enqueuedTaskIds.isNotEmpty) {
          phaseOverride = BatchPhase.draining;
        } else {
          phaseOverride = null;
        }
        refresh();
      },
      waitForDownloads: false,
    );
    final crawlResult = progress!;
    if (!interrupted &&
        monitorError == null &&
        !config.dryRun &&
        crawlResult.phase != BatchPhase.cancelled &&
        crawlResult.enqueuedTaskIds.isNotEmpty) {
      phaseOverride = BatchPhase.draining;
      Stopwatch? missingSince;
      while (!interrupted && monitorError == null) {
        refresh();
        final current = counts;
        if (current == null || current.isSettled) break;
        if (current.missing > 0 && current.active == 0 && current.queued == 0) {
          missingSince ??= Stopwatch()..start();
          if (missingSince.elapsed >= missingTaskTimeout) break;
        } else {
          missingSince = null;
        }
        await Future.any<void>([
          Future<void>.delayed(refreshInterval),
          stopSignal.future,
        ]);
      }
    }
  } catch (error) {
    runError = error;
  } finally {
    ticker.cancel();
    await subscription.cancel();
    if (interrupted && !config.dryRun) {
      await pauseOperation;
      // Cover any page that finished enqueueing right as SIGINT arrived.
      await attemptPause();
    }
  }

  final current = progress;
  if (current != null && monitorError == null) refresh();
  final failed = runError != null ||
      monitorError != null ||
      pauseError != null ||
      current == null ||
      current.phase == BatchPhase.failed ||
      current.phase == BatchPhase.cancelled ||
      current.pageErrors.isNotEmpty ||
      (counts?.hasFailures ?? false);
  if (current != null && monitorError == null) {
    phaseOverride = interrupted
        ? BatchPhase.cancelled
        : failed
            ? BatchPhase.failed
            : BatchPhase.completed;
    refresh();
  }

  if (interrupted) {
    if (pauseError == null) {
      sink.writeln(
        config.dryRun
            ? '검색을 중단했습니다.'
            : '검색을 중단하고 다운로드를 일시정지했습니다. getcomics resume 명령으로 재개할 수 있습니다.',
      );
    } else {
      sink.writeln('일시정지 중 오류: ${_clean(pauseError.toString())}');
    }
    return 130;
  }
  if (runError != null) sink.writeln('배치 오류: ${_clean(runError.toString())}');
  if (monitorError != null) {
    sink.writeln('진행률 확인 오류: ${_clean(monitorError.toString())}');
  }
  if ((counts?.missing ?? 0) > 0) {
    sink.writeln('다운로드 상태를 확인하지 못한 파일: ${counts!.missing}개');
  }
  if (config.dryRun && current != null) {
    sink.writeln(
      '검색 전용: ${current.pagesFetched}페이지, '
      '${current.discoveredPosts}게시물, ${current.discoveredFiles}파일 '
      '(다운로드 대상 ${current.eligibleFiles}개, 건너뜀 '
      '${current.skippedCompletedFiles + current.skippedUnsupportedFiles + current.skippedDuplicateInBatchFiles}개).',
    );
  }
  if (bell && useTty) sink.write('\x07');
  return failed || monitorError != null ? 1 : 0;
}

BatchCliCounts _count(int total, List<BatchCliTask> tasks) {
  var completed = 0;
  var active = 0;
  var queued = 0;
  var duplicates = 0;
  var failed = 0;
  var paused = 0;
  var cancelled = 0;
  var bytesPerSecond = 0.0;
  for (final task in tasks) {
    switch (task.status) {
      case DownloadStatus.completed:
        completed++;
      case DownloadStatus.resolving:
        active++;
      case DownloadStatus.downloading:
        active++;
        if (task.bytesPerSecond.isFinite && task.bytesPerSecond > 0) {
          bytesPerSecond += task.bytesPerSecond;
        }
      case DownloadStatus.queued:
        queued++;
      case DownloadStatus.skippedDuplicate:
        duplicates++;
      case DownloadStatus.failedDmca:
      case DownloadStatus.failedBrowserRequired:
      case DownloadStatus.failedRetryable:
        failed++;
      case DownloadStatus.paused:
        paused++;
      case DownloadStatus.cancelled:
        cancelled++;
    }
  }
  return BatchCliCounts(
    total: total,
    completed: completed,
    active: active,
    queued: queued,
    duplicates: duplicates,
    failed: failed,
    paused: paused,
    cancelled: cancelled,
    missing: total - tasks.length,
    bytesPerSecond: bytesPerSecond,
  );
}

String _phaseLabel(BatchPhase phase) => switch (phase) {
      BatchPhase.idle => '대기',
      BatchPhase.crawling => '크롤링 중',
      BatchPhase.draining => '다운로드 중',
      BatchPhase.completed => '완료',
      BatchPhase.cancelled => '중단',
      BatchPhase.failed => '오류',
    };

String _statusLabel(DownloadStatus status) => switch (status) {
      DownloadStatus.queued => '대기',
      DownloadStatus.resolving => '링크 확인',
      DownloadStatus.downloading => '다운로드 중',
      DownloadStatus.paused => '일시정지',
      DownloadStatus.completed => '완료',
      DownloadStatus.skippedDuplicate => '중복',
      DownloadStatus.failedDmca => '실패(DMCA)',
      DownloadStatus.failedBrowserRequired => '실패(브라우저 필요)',
      DownloadStatus.failedRetryable => '실패(재시도 가능)',
      DownloadStatus.cancelled => '취소',
    };

String _activeLine(BatchCliTask task) {
  final total = task.totalBytes;
  final percent = total != null && total > 0
      ? ' ${(100.0 * task.receivedBytes / total).clamp(0, 100).toStringAsFixed(0)}%'
      : '';
  return '  ${_statusLabel(task.status)}$percent | ${_speed(task.bytesPerSecond)}'
      ' | ${_clean(task.title)}';
}

String _speed(double bytesPerSecond) {
  final speed =
      bytesPerSecond.isFinite && bytesPerSecond > 0 ? bytesPerSecond : 0.0;
  if (speed >= 1024 * 1024) {
    return '${(speed / (1024 * 1024)).toStringAsFixed(2)} MB/s';
  }
  if (speed >= 1024) {
    return '${(speed / 1024).toStringAsFixed(1)} KB/s';
  }
  return '${speed.round()} B/s';
}

String _pageTotal(int? total) => total == null || total <= 0 ? '?' : '$total';

String _clean(String value) =>
    value.replaceAll(RegExp(r'[\x00-\x1f\x7f-\x9f\u2028\u2029]'), ' ');

String _clip(String value, int width) {
  if (width <= 0) return '';
  final safe = _clean(value);
  final runes = safe.runes;
  final used = runes.fold<int>(0, (sum, rune) => sum + _cellWidth(rune));
  if (used <= width) return safe;
  final buffer = StringBuffer();
  var cells = 0;
  for (final rune in runes) {
    final next = _cellWidth(rune);
    if (cells + next > width - 1) break;
    buffer.writeCharCode(rune);
    cells += next;
  }
  buffer.write('…');
  return buffer.toString();
}

int _cellWidth(int rune) {
  if ((rune >= 0x0300 && rune <= 0x036f) ||
      (rune >= 0xfe00 && rune <= 0xfe0f) ||
      rune == 0x200d) {
    return 0;
  }
  if ((rune >= 0x1100 && rune <= 0x115f) ||
      (rune >= 0x2329 && rune <= 0x232a) ||
      (rune >= 0x2e80 && rune <= 0xa4cf) ||
      (rune >= 0xac00 && rune <= 0xd7a3) ||
      (rune >= 0xf900 && rune <= 0xfaff) ||
      (rune >= 0xfe10 && rune <= 0xfe6f) ||
      (rune >= 0xff01 && rune <= 0xff60) ||
      (rune >= 0xffe0 && rune <= 0xffe6) ||
      (rune >= 0x1f300 && rune <= 0x1faff) ||
      (rune >= 0x20000 && rune <= 0x3fffd)) {
    return 2;
  }
  return 1;
}
