import 'package:getcomics_core/getcomics_core.dart';

/// Parses interactive CLI selection expressions such as:
/// - `all`
/// - `1,3-5`
/// - `2.1,2.3` (1-based sub-item selection inside post 2)
/// - combinations like `1, 2.1-2.2, 4`
class SelectionParser {
  static List<DownloadItem> parseSelection(
    String input,
    List<ComicPost> posts,
  ) {
    final trimmed = input.trim().toLowerCase();
    if (trimmed.isEmpty) return const [];
    if (trimmed == 'all' || trimmed == '*') {
      return [
        for (final post in posts) ...post.items,
      ];
    }

    final selected = <DownloadItem>[];
    final seenKeys = <String>{};

    void addItem(DownloadItem item) {
      final uid = '${item.postId}:${item.itemKey}';
      if (seenKeys.add(uid)) {
        selected.add(item);
      }
    }

    for (final rawToken in trimmed.split(',')) {
      final token = rawToken.trim();
      if (token.isEmpty) continue;

      // Sub-item range: `2.1-2.3` or `2.1-3`
      final subRangeMatch =
          RegExp(r'^(\d+)\.(\d+)-(?:(\d+)\.)?(\d+)$').firstMatch(token);
      if (subRangeMatch != null) {
        final postIdx = int.parse(subRangeMatch.group(1)!);
        final startSub = int.parse(subRangeMatch.group(2)!);
        final endPostIdx = subRangeMatch.group(3) != null
            ? int.parse(subRangeMatch.group(3)!)
            : postIdx;
        final endSub = int.parse(subRangeMatch.group(4)!);
        if (postIdx == endPostIdx &&
            postIdx >= 1 &&
            postIdx <= posts.length) {
          final post = posts[postIdx - 1];
          for (var s = startSub; s <= endSub; s++) {
            if (s >= 1 && s <= post.items.length) {
              addItem(post.items[s - 1]);
            }
          }
        }
        continue;
      }

      // Single sub-item: `2.1`
      final singleSubMatch = RegExp(r'^(\d+)\.(\d+)$').firstMatch(token);
      if (singleSubMatch != null) {
        final postIdx = int.parse(singleSubMatch.group(1)!);
        final subIdx = int.parse(singleSubMatch.group(2)!);
        if (postIdx >= 1 && postIdx <= posts.length) {
          final post = posts[postIdx - 1];
          if (subIdx >= 1 && subIdx <= post.items.length) {
            addItem(post.items[subIdx - 1]);
          }
        }
        continue;
      }

      // Post range: `1-5`
      final postRangeMatch = RegExp(r'^(\d+)-(\d+)$').firstMatch(token);
      if (postRangeMatch != null) {
        final start = int.parse(postRangeMatch.group(1)!);
        final end = int.parse(postRangeMatch.group(2)!);
        for (var i = start; i <= end; i++) {
          if (i >= 1 && i <= posts.length) {
            for (final item in posts[i - 1].items) {
              addItem(item);
            }
          }
        }
        continue;
      }

      // Single post: `3`
      final singlePost = int.tryParse(token);
      if (singlePost != null &&
          singlePost >= 1 &&
          singlePost <= posts.length) {
        for (final item in posts[singlePost - 1].items) {
          addItem(item);
        }
      }
    }

    return selected;
  }
}
