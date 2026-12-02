import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import '../../state/selection_provider.dart';
import '../widgets/comic_post_card.dart';
import '../widgets/download_panel.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({
    super.key,
    required this.searchFocusNode,
  });

  final FocusNode searchFocusNode;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    ref.read(selectionProvider.notifier).clear();
    ref.read(searchProvider.notifier).search(q);
  }

  Future<void> _downloadSelected() async {
    final searchState = ref.read(searchProvider);
    final selection = ref.read(selectionProvider);
    final items = SelectionNotifier.collectSelectedItems(
      selection,
      searchState.posts,
    );
    if (items.isEmpty) return;

    final postsById = {for (final p in searchState.posts) p.id: p};
    final manager = ref.read(downloadManagerProvider);
    final created = await manager.enqueueItems(
      items,
      postsById: postsById,
      searchQuery: searchState.query,
    );
    ref.read(selectionProvider.notifier).clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${created.length}개 파일을 다운로드 큐에 추가했습니다.'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final selection = ref.watch(selectionProvider);
    final completedKeys = ref.watch(completedItemKeysProvider);
    final settings = ref.watch(settingsProvider);

    final selectedCount = SelectionNotifier.countSelectedItems(selection);
    final allLoadedSelected = searchState.posts.isNotEmpty &&
        searchState.posts.every(
          (p) =>
              p.items.isEmpty ||
              SelectionNotifier.checkboxStateForPost(selection, p) == true,
        );

    return Column(
      children: [
        // Top Toolbar
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 340,
                child: TextField(
                  controller: _controller,
                  focusNode: widget.searchFocusNode,
                  decoration: InputDecoration(
                    hintText: '키워드 검색 (예: Batman, Spider-Man, Saga)',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: const OutlineInputBorder(),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _controller.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _runSearch(),
                ),
              ),
              FilledButton.icon(
                onPressed: searchState.isLoading ? null : _runSearch,
                icon: const Icon(Icons.search, size: 18),
                label: const Text('검색'),
              ),
              if (searchState.posts.isNotEmpty) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    if (allLoadedSelected) {
                      ref.read(selectionProvider.notifier).clear();
                    } else {
                      ref
                          .read(selectionProvider.notifier)
                          .selectAllLoaded(searchState.posts);
                    }
                  },
                  icon: Icon(
                    allLoadedSelected ? Icons.deselect : Icons.select_all,
                    size: 18,
                  ),
                  label: Text(allLoadedSelected ? '선택 해제' : '전체 선택'),
                ),
                Text(
                  '총 ${searchState.totalItems}건 중 ${searchState.posts.length}건',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              DropdownButton<FolderOrganizeMode>(
                value: settings.organizeMode,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final mode in FolderOrganizeMode.values)
                    DropdownMenuItem(
                      value: mode,
                      child: Text(
                        '정리: ${mode.displayName}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                ],
                onChanged: (mode) {
                  if (mode != null) {
                    ref
                        .read(settingsProvider.notifier)
                        .update(settings.copyWith(organizeMode: mode));
                  }
                },
              ),
              FilledButton.tonalIcon(
                onPressed: selectedCount > 0 ? _downloadSelected : null,
                icon: const Icon(Icons.download, size: 18),
                label: Text('선택 다운로드 ($selectedCount개 파일)'),
              ),
            ],
          ),
        ),
        // Body Split View
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 920;
              final resultsView = _ResultsList(
                searchState: searchState,
                selection: selection,
                completedKeys: completedKeys,
                onLoadMore: () => ref.read(searchProvider.notifier).loadMore(),
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(flex: 62, child: resultsView),
                    const VerticalDivider(width: 1),
                    const Expanded(flex: 38, child: DownloadPanel()),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 55, child: resultsView),
                  const Divider(height: 1),
                  const Expanded(flex: 45, child: DownloadPanel()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultsList extends ConsumerWidget {
  const _ResultsList({
    required this.searchState,
    required this.selection,
    required this.completedKeys,
    required this.onLoadMore,
  });

  final SearchState searchState;
  final Map<int, Set<String>> selection;
  final Set<String> completedKeys;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (searchState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (searchState.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            searchState.error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }
    if (searchState.posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              searchState.query.isEmpty
                  ? '상단 검색창에 키워드를 입력해 만화를 검색하세요.'
                  : '"${searchState.query}"에 대한 검색 결과가 없습니다.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    final itemCount =
        searchState.posts.length + (searchState.hasNextPage ? 1 : 0);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= searchState.posts.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: searchState.isLoadingMore
                  ? const CircularProgressIndicator()
                  : OutlinedButton.icon(
                      onPressed: onLoadMore,
                      icon: const Icon(Icons.expand_more),
                      label: Text(
                        '더 불러오기 (${searchState.page}/${searchState.totalPages} 페이지)',
                      ),
                    ),
            ),
          );
        }

        final post = searchState.posts[index];
        return ComicPostCard(
          post: post,
          selectionState: SelectionNotifier.checkboxStateForPost(
            selection,
            post,
          ),
          selectedItemKeys: selection[post.id] ?? const {},
          completedItemKeys: completedKeys,
          onTogglePost: () =>
              ref.read(selectionProvider.notifier).togglePost(post),
          onToggleItem: (item) =>
              ref.read(selectionProvider.notifier).toggleItem(post, item),
        );
      },
    );
  }
}
