import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:getcomics_cli/src/commands/batch_command.dart';
import 'package:getcomics_cli/src/commands/download_command.dart';
import 'package:getcomics_cli/src/commands/inspect_command.dart';
import 'package:getcomics_cli/src/commands/queue_command.dart';
import 'package:getcomics_cli/src/commands/search_command.dart';

Future<void> main(List<String> arguments) async {
  final runner = CommandRunner<int>(
    'getcomics',
    'getcomics.org 검색 및 고속 분할 다운로드 CLI',
  )
    ..addCommand(SearchCommand())
    ..addCommand(InspectCommand())
    ..addCommand(DownloadCommand())
    ..addCommand(BatchCommand())
    ..addCommand(QueueCommand())
    ..addCommand(ResumeCommand())
    ..addCommand(HistoryCommand());

  try {
    final code = await runner.run(arguments) ?? 0;
    exitCode = code;
  } on UsageException catch (e) {
    stderr.writeln(e);
    exitCode = 64;
  } catch (e) {
    stderr.writeln('오류: $e');
    exitCode = 1;
  }
}
