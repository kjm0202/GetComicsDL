import 'package:getcomics_cli/src/selection_parser.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:test/test.dart';

void main() {
  group('SelectionParser', () {
    ComicPost makePost(int id, int itemCount) {
      return ComicPost(
        id: id,
        title: 'Post $id',
        slug: 'post-$id',
        url: 'https://getcomics.org/?p=$id',
        publishedAt: DateTime(2026),
        description: '',
        categories: const [],
        items: [
          for (var i = 0; i < itemCount; i++)
            DownloadItem(
              itemKey: '${id}_$i',
              postId: id,
              postTitle: 'Post $id',
              label: 'Part ${i + 1}',
              mirrors: const [],
            ),
        ],
      );
    }

    final posts = [
      makePost(100, 1),
      makePost(200, 3),
      makePost(300, 2),
      makePost(400, 1),
    ];

    test('parses all, ranges, and sub-item selections without duplicates', () {
      expect(
        SelectionParser.parseSelection('all', posts).map((e) => e.itemKey),
        ['100_0', '200_0', '200_1', '200_2', '300_0', '300_1', '400_0'],
      );

      expect(
        SelectionParser.parseSelection('1, 2.1, 2.3, 3-4', posts)
            .map((e) => e.itemKey),
        ['100_0', '200_0', '200_2', '300_0', '300_1', '400_0'],
      );

      expect(
        SelectionParser.parseSelection('2.1-2.2, 2.1', posts)
            .map((e) => e.itemKey),
        ['200_0', '200_1'],
      );
    });
  });
}
