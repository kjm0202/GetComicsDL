import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

/// Tracks selected sub-items keyed by `postId -> Set<itemKey>`.
class SelectionNotifier extends Notifier<Map<int, Set<String>>> {
  @override
  Map<int, Set<String>> build() => const {};

  /// Tri-state checkbox value for [post]: `true` (all), `false` (none), `null` (partial).
  static bool? checkboxStateForPost(
    Map<int, Set<String>> selection,
    ComicPost post,
  ) {
    if (post.items.isEmpty) return false;
    final selectedKeys = selection[post.id];
    if (selectedKeys == null || selectedKeys.isEmpty) return false;
    final count =
        post.items.where((it) => selectedKeys.contains(it.itemKey)).length;
    if (count == 0) return false;
    if (count == post.items.length) return true;
    return null;
  }

  static bool isItemSelected(
    Map<int, Set<String>> selection,
    int postId,
    String itemKey,
  ) {
    return selection[postId]?.contains(itemKey) ?? false;
  }

  static int countSelectedItems(Map<int, Set<String>> selection) {
    var sum = 0;
    for (final set in selection.values) {
      sum += set.length;
    }
    return sum;
  }

  static List<DownloadItem> collectSelectedItems(
    Map<int, Set<String>> selection,
    List<ComicPost> posts,
  ) {
    final items = <DownloadItem>[];
    for (final post in posts) {
      final selectedKeys = selection[post.id];
      if (selectedKeys == null || selectedKeys.isEmpty) continue;
      for (final item in post.items) {
        if (selectedKeys.contains(item.itemKey)) {
          items.add(item);
        }
      }
    }
    return items;
  }

  void togglePost(ComicPost post) {
    if (post.items.isEmpty) return;
    final current = Map<int, Set<String>>.from(state);
    final currentState = checkboxStateForPost(current, post);
    if (currentState == true) {
      current.remove(post.id);
    } else {
      current[post.id] = {for (final item in post.items) item.itemKey};
    }
    state = current;
  }

  void toggleItem(ComicPost post, DownloadItem item) {
    final current = Map<int, Set<String>>.from(state);
    final set = Set<String>.from(current[post.id] ?? const {});
    if (set.contains(item.itemKey)) {
      set.remove(item.itemKey);
    } else {
      set.add(item.itemKey);
    }
    if (set.isEmpty) {
      current.remove(post.id);
    } else {
      current[post.id] = set;
    }
    state = current;
  }

  void selectAllLoaded(List<ComicPost> posts) {
    final next = <int, Set<String>>{};
    for (final post in posts) {
      if (post.items.isEmpty) continue;
      next[post.id] = {for (final item in post.items) item.itemKey};
    }
    state = next;
  }

  void clear() {
    state = const {};
  }
}

final selectionProvider =
    NotifierProvider<SelectionNotifier, Map<int, Set<String>>>(
  SelectionNotifier.new,
);
