import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../cli_renderer.dart';

class InspectCommand extends Command<int> {
  @override
  String get name => 'inspect';

  @override
  String get description => '특정 게시물 ID 또는 URL의 하위 파일 및 미러 목록을 확인합니다.';

  @override
  String get invocation => '${runner?.executableName} inspect <post-id-or-url>';

  @override
  Future<int> run() async {
    final rest = argResults?.rest ?? const [];
    if (rest.isEmpty) {
      usageException('게시물 ID 또는 URL을 입력하세요.');
    }
    final target = rest.first.trim();

    final store = SembastAppStateStore();
    await store.init();
    final completedKeys = await store.loadCompletedItemKeys();
    await store.close();

    final api = FallbackGetComicsDataSource();
    try {
      final postId = int.tryParse(target);
      final post = postId != null
          ? await api.getPostById(postId)
          : await api.getPostByUrl(target);
      if (post == null) {
        stderr.writeln('게시물을 찾을 수 없습니다: $target');
        return 1;
      }
      stdout.writeln('제목: ${post.title}');
      stdout.writeln('URL: ${post.url}');
      stdout.writeln(
        '메타: 연도=${post.year ?? "-"} | 언어=${post.language ?? "-"} | 포맷=${post.imageFormat ?? "-"} | 용량=${post.sizeLabel ?? "-"}',
      );
      stdout.writeln('');
      CliRenderer.printPostItems(post, completedItemKeys: completedKeys);
      return 0;
    } finally {
      api.close();
    }
  }
}
