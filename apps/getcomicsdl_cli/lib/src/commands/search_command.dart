import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../cli_renderer.dart';

class SearchCommand extends Command<int> {
  SearchCommand() {
    argParser
      ..addOption('page', abbr: 'p', defaultsTo: '1', help: '페이지 번호')
      ..addOption('limit', abbr: 'l', defaultsTo: '20', help: '페이지당 결과 수')
      ..addFlag('json', negatable: false, help: 'JSON 형식으로 출력');
  }

  @override
  String get name => 'search';

  @override
  String get description => 'getcomics.org에서 키워드로 만화 게시물을 검색합니다.';

  @override
  String get invocation => '${runner?.executableName} search <keyword>';

  @override
  Future<int> run() async {
    final rest = argResults?.rest ?? const [];
    if (rest.isEmpty) {
      usageException('검색할 키워드를 입력하세요.');
    }
    final query = rest.join(' ');
    final page = int.tryParse(argResults?['page'] as String? ?? '1') ?? 1;
    final limit = int.tryParse(argResults?['limit'] as String? ?? '20') ?? 20;
    final asJson = argResults?['json'] as bool? ?? false;

    final store = SembastAppStateStore();
    await store.init();
    final completedKeys = await store.loadCompletedItemKeys();
    await store.close();

    final api = FallbackGetComicsDataSource();
    try {
      final res = await api.search(query, page: page, perPage: limit);
      if (asJson) {
        stdout.writeln(
          jsonEncode({
            'query': res.query,
            'page': res.page,
            'totalItems': res.totalItems,
            'totalPages': res.totalPages,
            'posts': [
              for (final p in res.posts)
                {
                  'id': p.id,
                  'title': p.title,
                  'url': p.url,
                  'year': p.year,
                  'size': p.sizeLabel,
                  'items': p.items.map((i) => i.toJson()).toList(),
                },
            ],
          }),
        );
        return 0;
      }

      stdout.writeln(
        '검색어 "$query" — 총 ${res.totalItems}건 (${res.page}/${res.totalPages} 페이지)\n',
      );
      CliRenderer.printPostsTable(res.posts, completedItemKeys: completedKeys);
      return 0;
    } finally {
      api.close();
    }
  }
}
