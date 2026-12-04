import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../l10n/l10n_extensions.dart';
import '../../state/batch_provider.dart';
import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import '../../state/selection_provider.dart';
import '../adaptive/adaptive.dart';
import '../platform_style.dart';
import '../shells/macos_app_shell.dart';
import '../widgets/batch_download_dialog.dart';
import '../widgets/batch_progress_banner.dart';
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
    ref.read(searchProvider.notifier).search(_controller.text);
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
      final l10n = context.l10n;
      showAdaptiveBanner(
        context,
        title: l10n.enqueuedBannerTitle,
        message: l10n.enqueuedBannerMessage(created.length),
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> _openBatchDownload() async {
    final searchState = ref.read(searchProvider);
    final query = searchState.query.trim();
    if (query.isEmpty) return;

    final settings = ref.read(settingsProvider);
    final config = await showBatchDownloadDialog(
      context,
      query: query,
      estimatedTotalItems: searchState.totalItems > 0
          ? searchState.totalItems
          : searchState.posts.length,
      estimatedTotalPages:
          searchState.totalPages > 0 ? searchState.totalPages : 1,
      currentSettings: settings,
    );
    if (config == null || !mounted) return;

    unawaited(
      ref.read(batchProvider.notifier).startBatch(config).catchError((Object e) {
        if (mounted) {
          showAdaptiveBanner(
            context,
            title: context.l10n.batchErrorBannerTitle,
            message: '$e',
          );
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final selection = ref.watch(selectionProvider);
    final completedKeys = ref.watch(completedItemKeysProvider);
    final settings = ref.watch(settingsProvider);
    final batchState = ref.watch(batchProvider);
    final isBatchRunning = batchState?.isRunning ?? false;
    final style = UiStyleScope.of(context);

    final hasNativeWindowToolbar =
        style == UiStyle.macos && useMacosNativeWindowToolbar;

    final selectedCount = SelectionNotifier.countSelectedItems(selection);
    final allLoadedSelected = searchState.posts.isNotEmpty &&
        searchState.posts.every(
          (p) =>
              p.items.isEmpty ||
              SelectionNotifier.checkboxStateForPost(selection, p) == true,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!hasNativeWindowToolbar)
          _FullWidthSearchHeader(
            controller: _controller,
            focusNode: widget.searchFocusNode,
            searchState: searchState,
            settings: settings,
            selectedCount: selectedCount,
            allLoadedSelected: allLoadedSelected,
            isBatchRunning: isBatchRunning,
            onTextChanged: () => setState(() {}),
            onSearch: _runSearch,
            onToggleSelectAll: () {
              if (allLoadedSelected) {
                ref.read(selectionProvider.notifier).clear();
              } else {
                ref
                    .read(selectionProvider.notifier)
                    .selectAllLoaded(searchState.posts);
              }
            },
            onOrganizeChanged: (mode) {
              ref
                  .read(settingsProvider.notifier)
                  .update(settings.copyWith(organizeMode: mode));
            },
            onDownloadSelected: _downloadSelected,
            onBatchDownload: _openBatchDownload,
          ),
        const BatchProgressBanner(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 920;
              final resultsView = _ResultsList(
                searchState: searchState,
                selection: selection,
                completedKeys: completedKeys,
                hasNativeWindowToolbar: hasNativeWindowToolbar,
                onLoadMore: () => ref.read(searchProvider.notifier).loadMore(),
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(flex: 62, child: resultsView),
                    const AdaptiveVerticalDivider(),
                    const Expanded(flex: 38, child: DownloadPanel()),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 55, child: resultsView),
                  const AdaptiveDivider(),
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

class _FullWidthSearchHeader extends StatelessWidget {
  const _FullWidthSearchHeader({
    required this.controller,
    required this.focusNode,
    required this.searchState,
    required this.settings,
    required this.selectedCount,
    required this.allLoadedSelected,
    required this.isBatchRunning,
    required this.onTextChanged,
    required this.onSearch,
    required this.onToggleSelectAll,
    required this.onOrganizeChanged,
    required this.onDownloadSelected,
    required this.onBatchDownload,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final SearchState searchState;
  final AppSettings settings;
  final int selectedCount;
  final bool allLoadedSelected;
  final bool isBatchRunning;
  final VoidCallback onTextChanged;
  final VoidCallback onSearch;
  final VoidCallback onToggleSelectAll;
  final ValueChanged<FolderOrganizeMode> onOrganizeChanged;
  final VoidCallback onDownloadSelected;
  final VoidCallback onBatchDownload;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          bottom: BorderSide(color: palette.divider),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final l10n = context.l10n;
          final searchField = AdaptiveSearchField(
            controller: controller,
            focusNode: focusNode,
            placeholder: l10n.searchFieldPlaceholder,
            onChanged: (_) => onTextChanged(),
            onSubmitted: (_) => onSearch(),
            onClear: onTextChanged,
          );
          final searchBtn = AdaptiveButton(
            label: l10n.searchButton,
            icon: cupertino.CupertinoIcons.search,
            sfSymbol: 'magnifyingglass',
            variant: AdaptiveButtonVariant.primary,
            onPressed: searchState.isLoading ? null : onSearch,
          );
          final organizeDropdown = AdaptiveDropdown<FolderOrganizeMode>(
            value: settings.organizeMode,
            options: [
              for (final mode in FolderOrganizeMode.values)
                AdaptiveDropdownOption(
                  value: mode,
                  label: l10n.organizeDropdownLabel(mode.localizedName(l10n)),
                ),
            ],
            onChanged: onOrganizeChanged,
          );
          final downloadBtn = AdaptiveButton(
            label: l10n.downloadSelectedWithCount(selectedCount),
            icon: cupertino.CupertinoIcons.arrow_down_circle,
            sfSymbol: 'arrow.down.circle',
            variant: AdaptiveButtonVariant.tonal,
            onPressed: selectedCount > 0 ? onDownloadSelected : null,
          );
          final batchBtn = AdaptiveButton(
            label: isBatchRunning ? l10n.batchRunning : l10n.batchDownload,
            icon: cupertino.CupertinoIcons.square_stack_3d_down_right,
            sfSymbol: 'square.stack.3d.down.right',
            variant: AdaptiveButtonVariant.primary,
            onPressed: searchState.query.isNotEmpty &&
                    searchState.posts.isNotEmpty &&
                    !isBatchRunning
                ? onBatchDownload
                : null,
          );

          final actions = Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (searchState.posts.isNotEmpty) ...[
                AdaptiveButton(
                  label: allLoadedSelected ? l10n.deselectAll : l10n.selectAll,
                  icon: allLoadedSelected
                      ? cupertino.CupertinoIcons.clear_circled
                      : cupertino.CupertinoIcons.checkmark_square,
                  sfSymbol: allLoadedSelected ? 'xmark.square' : 'checkmark.square',
                  variant: AdaptiveButtonVariant.outlined,
                  onPressed: onToggleSelectAll,
                ),
                Text(
                  l10n.resultsCountSummary(
                    searchState.totalItems,
                    searchState.posts.length,
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
              organizeDropdown,
              downloadBtn,
              batchBtn,
            ],
          );

          if (UiStyleScope.of(context) == UiStyle.windows) return actions;

          final searchControls = Row(
            children: [
              Expanded(child: searchField),
              const SizedBox(width: 8),
              searchBtn,
            ],
          );
          if (constraints.maxWidth >= 1280) {
            return Row(children: [
              Expanded(child: searchControls),
              const SizedBox(width: 12),
              Flexible(
                flex: 0,
                child: actions,
              ),
            ]);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              searchControls,
              const SizedBox(height: 8),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _ResultsList extends ConsumerWidget {
  const _ResultsList({
    required this.searchState,
    required this.selection,
    required this.completedKeys,
    required this.hasNativeWindowToolbar,
    required this.onLoadMore,
  });

  final SearchState searchState;
  final Map<int, Set<String>> selection;
  final Set<String> completedKeys;
  final bool hasNativeWindowToolbar;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;

    if (searchState.isLoading) {
      return const Center(
        child: cupertino.CupertinoActivityIndicator(radius: 14),
      );
    }
    if (searchState.errorKind != null) {
      final detail = searchState.errorDetail ?? '';
      final errorText = switch (searchState.errorKind!) {
        SearchErrorKind.searchFailed => l10n.searchErrorMessage(detail),
        SearchErrorKind.loadMoreFailed => l10n.loadMoreErrorMessage(detail),
      };
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            errorText,
            style: TextStyle(
              color: palette.error,
              decoration: TextDecoration.none,
            ),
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
              cupertino.CupertinoIcons.book,
              size: 52,
              color: palette.textSecondary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              searchState.query.isEmpty
                  ? (hasNativeWindowToolbar
                      ? l10n.emptySearchHintToolbar
                      : l10n.emptySearchHintDefault)
                  : l10n.noSearchResults(searchState.query),
              style: TextStyle(
                fontSize: 14,
                color: palette.textSecondary,
                decoration: TextDecoration.none,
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
                  ? const cupertino.CupertinoActivityIndicator()
                  : AdaptiveButton(
                      label: l10n.loadMorePages(
                        searchState.page,
                        searchState.totalPages,
                      ),
                      icon: cupertino.CupertinoIcons.chevron_down,
                      variant: AdaptiveButtonVariant.outlined,
                      useNativeControl: false,
                      onPressed: onLoadMore,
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
