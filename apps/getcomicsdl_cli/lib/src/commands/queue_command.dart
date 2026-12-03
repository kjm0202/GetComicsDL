import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../cli_renderer.dart';

class QueueCommand extends Command<int> {
  QueueCommand() {
    argParser.addFlag(
      'clear-completed',
      negatable: false,
      help: '완료/중복/취소된 항목을 큐에서 제거합니다.',
    );
  }

  @override
  String get name => 'queue';

  @override
  String get description => '저장된 다운로드 큐 상태를 확인합니다.';

  @override
  Future<int> run() async {
    final clear = argResults?['clear-completed'] as bool? ?? false;
    final store = SembastAppStateStore();
    await store.init();
    try {
      if (clear) {
        await store.clearCompletedTasks();
        stdout.writeln('완료된 큐 항목을 정리했습니다.');
      }
      final tasks = await store.loadTasks();
      if (tasks.isEmpty) {
        stdout.writeln('저장된 큐 항목이 없습니다.');
        return 0;
      }
      for (final task in tasks) {
        stdout.writeln(CliRenderer.renderTaskLine(task));
      }
      return 0;
    } finally {
      await store.close();
    }
  }
}

class ResumeCommand extends Command<int> {
  ResumeCommand() {
    argParser
      ..addFlag('notify', defaultsTo: true, help: '완료 시 OS 알림 표시')
      ..addFlag('bell', negatable: false, help: '완료 시 터미널 벨(\\a) 울림');
  }

  @override
  String get name => 'resume';

  @override
  String get description => '일시정지되거나 중단된 다운로드 큐를 이어받습니다.';

  @override
  Future<int> run() async {
    final notifyEnabled = argResults?['notify'] as bool? ?? true;
    final bell = argResults?['bell'] as bool? ?? false;

    final store = SembastAppStateStore();
    await store.init();
    final manager = DownloadManager(
      store: store,
      notificationService: notifyEnabled
          ? ProcessOsNotificationService(terminalBell: bell)
          : const NoopNotificationService(),
    );
    try {
      await manager.initialize();
      final pending = manager.tasks
          .where(
            (t) =>
                t.status == DownloadStatus.paused ||
                t.status == DownloadStatus.queued,
          )
          .toList();
      if (pending.isEmpty) {
        stdout.writeln('이어받을 항목이 없습니다.');
        return 0;
      }
      stdout.writeln('${pending.length}개 항목을 이어받습니다...\n');
      await manager.resumeAll();
      return await runDownloadBatch(manager: manager, initialTasks: pending);
    } finally {
      await manager.dispose();
      await store.close();
    }
  }
}

class HistoryCommand extends Command<int> {
  HistoryCommand() {
    argParser
      ..addOption('search', abbr: 's', help: '이력 필터 키워드')
      ..addOption('limit', abbr: 'l', defaultsTo: '50', help: '표시 개수')
      ..addFlag('clear', negatable: false, help: '모든 다운로드 이력을 삭제합니다.');
  }

  @override
  String get name => 'history';

  @override
  String get description => '다운로드 완료 이력을 조회합니다.';

  @override
  Future<int> run() async {
    final clear = argResults?['clear'] as bool? ?? false;
    final query = argResults?['search'] as String?;
    final limit = int.tryParse(argResults?['limit'] as String? ?? '50') ?? 50;

    final store = SembastAppStateStore();
    await store.init();
    try {
      if (clear) {
        await store.clearHistory();
        stdout.writeln('다운로드 이력을 모두 삭제했습니다.');
        return 0;
      }
      final entries = await store.loadHistory(query: query, limit: limit);
      if (entries.isEmpty) {
        stdout.writeln('다운로드 완료 이력이 없습니다.');
        return 0;
      }
      for (final e in entries) {
        final exists = File(e.savedPath).existsSync() ? '존재함' : '파일없음';
        stdout.writeln(
          '• ${e.fileName} (${CliRenderer.formatBytes(e.fileSizeBytes)}) [$exists | ${e.mirrorHost.displayName}]',
        );
        stdout.writeln('  ${e.savedPath} (${e.completedAt.toLocal()})');
      }
      return 0;
    } finally {
      await store.close();
    }
  }
}
