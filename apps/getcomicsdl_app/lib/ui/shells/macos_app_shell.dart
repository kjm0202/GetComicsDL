import 'dart:async';
import 'dart:io';

import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../state/batch_provider.dart';
import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import '../../state/selection_provider.dart';
import '../adaptive/adaptive.dart';
import '../platform_style.dart';
import '../widgets/batch_download_dialog.dart';
import 'shell_controller.dart';

bool get useMacosNativeWindowToolbar =>
    Platform.isMacOS && adaptiveUseNativePlatformViews;

/// macOS desktop shell built on [cupertino.CupertinoApp] + `cupertino_native_better`
/// using native AppKit split-view sidebar (`CNTabBarNative`) and `NSToolbar`
/// (`CNToolbar` + `CNToolbarSidebarTrackingSeparator` + `CNToolbarSearch`).
class MacosAppShell extends ConsumerStatefulWidget {
  const MacosAppShell({super.key});

  @override
  ConsumerState<MacosAppShell> createState() => _MacosAppShellState();
}

class _MacosAppShellState extends ConsumerState<MacosAppShell> {
  final _comicSearchController = cn.CNTabBarSearchController();
  final _historySearchController = cn.CNTabBarSearchController();
  bool _nativeSidebarEnabled = false;
  int? _lastActiveBadge;
  String? _lastNativeSidebarLang;

  Future<void> _enableNativeSidebar(AppLocalizations l10n) async {
    if (!mounted) return;
    if (cn.CNTabBarNative.isEnabled) {
      try {
        await cn.CNTabBarNative.disable();
      } catch (_) {}
      if (!mounted) return;
    }
    final tasks = ref.read(tasksProvider).value ?? const [];
    final active = tasks.where((t) => t.status.isActive).length;
    try {
      await cn.CNTabBarNative.enable(
        asRoot: true,
        showCloseButton: false,
        selectedIndex: ref.read(selectedTabProvider),
        tabs: [
          cn.CNTab(
            title: l10n.navSearchQueue,
            sfSymbol: const cn.CNSymbol('magnifyingglass'),
            badgeCount: active > 0 ? active : null,
          ),
          cn.CNTab(
            title: l10n.navHistory,
            sfSymbol: const cn.CNSymbol('clock'),
          ),
          cn.CNTab(
            title: l10n.navSettings,
            sfSymbol: const cn.CNSymbol('gearshape'),
          ),
        ],
        onTabSelected: (idx) {
          if (mounted) {
            ref.read(selectedTabProvider.notifier).select(idx);
          }
        },
      );
      if (mounted) {
        setState(() {
          _nativeSidebarEnabled = cn.CNTabBarNative.isEnabled;
          _lastActiveBadge = active;
        });
      }
    } catch (_) {
      // Fallback gracefully to Flutter _MacosSidebar if native enable fails.
    }
  }

  @override
  void dispose() {
    if (useMacosNativeWindowToolbar) {
      unawaited(cn.CNTabBarNative.disable());
    }
    _comicSearchController.dispose();
    _historySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(selectedTabProvider, (_, next) {
      if (_nativeSidebarEnabled) {
        unawaited(cn.CNTabBarNative.setSelectedIndex(next));
      }
    });

    final overrideLocale = ref.watch(appLocaleProvider);

    return cupertino.CupertinoApp(
      title: 'GetComicsDL',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [cn.CNTabBarRouteObserver()],
      locale: overrideLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: appLocaleListResolutionCallback,
      localizationsDelegates: baseAppLocalizationDelegates,
      theme: const cupertino.CupertinoThemeData(
        primaryColor: cupertino.CupertinoColors.systemIndigo,
      ),
      home: AppShellCoordinator(
        onFocusSearch: useMacosNativeWindowToolbar
            ? () => _comicSearchController.activateSearch()
            : null,
        builder: (
          ctx, {
          required selectedIndex,
          required onSelectIndex,
          required activeCount,
          required pages,
          required searchFocusNode,
        }) {
          final l10n = ctx.l10n;
          if (useMacosNativeWindowToolbar &&
              _lastNativeSidebarLang != l10n.localeName) {
            _lastNativeSidebarLang = l10n.localeName;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              unawaited(_enableNativeSidebar(l10n));
            });
          }
          if (_nativeSidebarEnabled && _lastActiveBadge != activeCount) {
            _lastActiveBadge = activeCount;
            unawaited(
              cn.CNTabBarNative.setBadgeCounts([
                activeCount > 0 ? activeCount : null,
                null,
                null,
              ]),
            );
          }

          final palette = AdaptivePalette.of(ctx);
          final contentStack = IndexedStack(
            index: selectedIndex,
            children: pages,
          );

          return cupertino.CupertinoPageScaffold(
            backgroundColor: palette.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (useMacosNativeWindowToolbar)
                  _MacosWindowToolbar(
                    selectedIndex: selectedIndex,
                    comicSearchController: _comicSearchController,
                    historySearchController: _historySearchController,
                  ),
                Expanded(
                  child: _nativeSidebarEnabled
                      ? contentStack
                      : Row(
                          children: [
                            _MacosSidebar(
                              selectedIndex: selectedIndex,
                              activeCount: activeCount,
                              onSelect: onSelectIndex,
                            ),
                            const AdaptiveVerticalDivider(),
                            Expanded(child: contentStack),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MacosWindowToolbar extends ConsumerWidget {
  const _MacosWindowToolbar({
    required this.selectedIndex,
    required this.comicSearchController,
    required this.historySearchController,
  });

  final int selectedIndex;
  final cn.CNTabBarSearchController comicSearchController;
  final cn.CNTabBarSearchController historySearchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (selectedIndex == 0) {
      final searchState = ref.watch(searchProvider);
      final selection = ref.watch(selectionProvider);
      final settings = ref.watch(settingsProvider);
      final batchState = ref.watch(batchProvider);
      final isBatchRunning = batchState?.isRunning ?? false;
      final selectedCount = SelectionNotifier.countSelectedItems(selection);
      final allLoadedSelected = searchState.posts.isNotEmpty &&
          searchState.posts.every(
            (p) =>
                p.items.isEmpty ||
                SelectionNotifier.checkboxStateForPost(selection, p) == true,
          );
      final subtitle = selectedCount > 0
          ? l10n.selectedFilesSubtitle(
              selectedCount,
              settings.organizeMode.localizedName(l10n),
            )
          : searchState.isLoading
              ? l10n.searchingStatus
              : searchState.posts.isNotEmpty
                  ? l10n.resultsCountSummary(
                      searchState.totalItems,
                      searchState.posts.length,
                    )
                  : '';

      return cn.CNToolbar(
        title: l10n.navSearchQueue,
        subtitle: subtitle,
        showsTitle: true,
        style: cn.CNToolbarStyle.unified,
        items: [
          const cn.CNToolbarSidebarToggle(),
          const cn.CNToolbarSidebarTrackingSeparator(),
          cn.CNToolbarMenu(
            id: 'organize',
            label: l10n.organizeToolbarLabel,
            icon: const cn.CNSymbol('folder'),
            tooltip: l10n.organizeToolbarTooltip(
              settings.organizeMode.localizedName(l10n),
            ),
            showsIndicator: true,
            centered: true,
            items: [
              for (final mode in FolderOrganizeMode.values)
                cn.CNPopupMenuItem(
                  label: mode.localizedName(l10n),
                  checked: settings.organizeMode == mode,
                ),
            ],
            onSelected: (path) {
              if (path.isEmpty) return;
              final idx = path.first;
              if (idx >= 0 && idx < FolderOrganizeMode.values.length) {
                ref.read(settingsProvider.notifier).update(
                      settings.copyWith(
                        organizeMode: FolderOrganizeMode.values[idx],
                      ),
                    );
              }
            },
          ),
          cn.CNToolbarSearch(
            id: 'comicSearch',
            label: l10n.searchComicsPlaceholder,
            placeholder: l10n.searchToolbarPlaceholder,
            width: 280,
            controller: comicSearchController,
            onSubmitted: ref.read(searchProvider.notifier).search,
          ),
          cn.CNToolbarButton(
            id: 'selectAll',
            label: allLoadedSelected ? l10n.deselectAll : l10n.selectAll,
            icon: cn.CNSymbol(
              allLoadedSelected ? 'xmark.square' : 'checkmark.square',
            ),
            tooltip: allLoadedSelected
                ? l10n.deselectAllTooltip
                : l10n.selectAllTooltip,
            enabled: searchState.posts.isNotEmpty,
            centered: true,
            onPressed: () {
              if (allLoadedSelected) {
                ref.read(selectionProvider.notifier).clear();
              } else {
                ref
                    .read(selectionProvider.notifier)
                    .selectAllLoaded(searchState.posts);
              }
            },
          ),
          cn.CNToolbarButton(
            id: 'download',
            label: l10n.downloadSelectedLabel,
            icon: const cn.CNSymbol('arrow.down.circle.fill'),
            tooltip: l10n.downloadSelectedTooltip(selectedCount),
            style: selectedCount > 0
                ? cn.CNToolbarItemStyle.prominent
                : cn.CNToolbarItemStyle.plain,
            badge: selectedCount > 0
                ? cn.CNToolbarBadge.count(selectedCount)
                : null,
            enabled: selectedCount > 0,
            centered: true,
            onPressed: () async {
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
              if (context.mounted) {
                showAdaptiveBanner(
                  context,
                  title: l10n.enqueuedBannerTitle,
                  message: l10n.enqueuedBannerMessage(created.length),
                  duration: const Duration(seconds: 2),
                );
              }
            },
          ),
          cn.CNToolbarButton(
            id: 'batchDownload',
            label: isBatchRunning ? l10n.batchRunning : l10n.batchDownload,
            icon: const cn.CNSymbol('square.stack.3d.down.right'),
            tooltip: l10n.batchDownloadTooltip,
            enabled: searchState.query.isNotEmpty &&
                searchState.posts.isNotEmpty &&
                !isBatchRunning,
            centered: true,
            onPressed: () async {
              final query = searchState.query.trim();
              if (query.isEmpty) return;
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
              if (config == null || !context.mounted) return;
              unawaited(
                ref
                    .read(batchProvider.notifier)
                    .startBatch(config)
                    .catchError((Object e) {
                  if (context.mounted) {
                    showAdaptiveBanner(
                      context,
                      title: l10n.batchErrorBannerTitle,
                      message: '$e',
                    );
                  }
                }),
              );
            },
          ),
        ],
      );
    }

    if (selectedIndex == 1) {
      final entries = ref.watch(historyProvider);
      return cn.CNToolbar(
        title: l10n.navHistory,
        subtitle: entries.isNotEmpty
            ? l10n.historyTotalCount(entries.length)
            : '',
        showsTitle: true,
        style: cn.CNToolbarStyle.unified,
        items: [
          const cn.CNToolbarSidebarToggle(),
          const cn.CNToolbarSidebarTrackingSeparator(),
          cn.CNToolbarSearch(
            id: 'historySearch',
            label: l10n.historySearchPlaceholder,
            placeholder: l10n.historySearchPlaceholder,
            width: 260,
            controller: historySearchController,
            onChanged: (q) =>
                ref.read(historyFilterProvider.notifier).setFilter(q),
          ),
          cn.CNToolbarButton(
            id: 'refreshHistory',
            label: l10n.refresh,
            icon: const cn.CNSymbol('arrow.clockwise'),
            tooltip: l10n.refresh,
            centered: true,
            onPressed: () => ref.read(historyProvider.notifier).refresh(),
          ),
          cn.CNToolbarButton(
            id: 'clearHistory',
            label: l10n.clearHistory,
            icon: const cn.CNSymbol('trash'),
            tooltip: l10n.clearHistoryTooltip,
            enabled: entries.isNotEmpty,
            centered: true,
            onPressed: () async {
              final confirm = await showAdaptiveConfirmDialog(
                context,
                title: l10n.clearHistoryDialogTitle,
                message: l10n.clearHistoryDialogMessage,
                confirmLabel: l10n.delete,
                destructive: true,
              );
              if (confirm) {
                await ref.read(historyProvider.notifier).clearAll();
              }
            },
          ),
        ],
      );
    }

    return cn.CNToolbar(
      title: l10n.navSettings,
      subtitle: 'GetComicsDL',
      style: cn.CNToolbarStyle.unified,
      items: const [
        cn.CNToolbarSidebarToggle(),
        cn.CNToolbarSidebarTrackingSeparator(),
      ],
    );
  }
}

class _MacosSidebar extends StatelessWidget {
  const _MacosSidebar({
    required this.selectedIndex,
    required this.activeCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int activeCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    return Container(
      width: 186,
      color: palette.surfaceVariant.withValues(alpha: 0.72),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              l10n.sidebarLibrary,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _SidebarItem(
            icon: cupertino.CupertinoIcons.search,
            label: l10n.navSearchQueue,
            badgeCount: activeCount,
            selected: selectedIndex == 0,
            onTap: () => onSelect(0),
          ),
          const SizedBox(height: 4),
          _SidebarItem(
            icon: cupertino.CupertinoIcons.clock,
            label: l10n.navHistory,
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
          ),
          const SizedBox(height: 4),
          _SidebarItem(
            icon: cupertino.CupertinoIcons.gear,
            label: l10n.navSettings,
            selected: selectedIndex == 2,
            onTap: () => onSelect(2),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.macosNativeUi,
              style: TextStyle(
                fontSize: 11,
                color: palette.textSecondary,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? palette.primary.withValues(alpha: 0.16)
              : const Color(0x00000000),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? palette.primary : palette.textSecondary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? palette.primary : palette.textPrimary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: palette.onPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
