import 'dart:async';
import 'dart:io';

import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:material_ui/material_ui.dart' show DefaultMaterialLocalizations;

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

  @override
  void initState() {
    super.initState();
    if (useMacosNativeWindowToolbar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_enableNativeSidebar());
      });
    }
  }

  Future<void> _enableNativeSidebar() async {
    if (!mounted) return;
    final tasks = ref.read(tasksProvider).value ?? const [];
    final active = tasks.where((t) => t.status.isActive).length;
    try {
      await cn.CNTabBarNative.enable(
        asRoot: true,
        showCloseButton: false,
        selectedIndex: ref.read(selectedTabProvider),
        tabs: [
          cn.CNTab(
            title: '검색 & 큐',
            sfSymbol: const cn.CNSymbol('magnifyingglass'),
            badgeCount: active > 0 ? active : null,
          ),
          const cn.CNTab(
            title: '다운로드 이력',
            sfSymbol: cn.CNSymbol('clock'),
          ),
          const cn.CNTab(
            title: '설정',
            sfSymbol: cn.CNSymbol('gearshape'),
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

    return cupertino.CupertinoApp(
      title: 'GetComics Downloader',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [cn.CNTabBarRouteObserver()],
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        cupertino.DefaultCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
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
        }) {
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
          ? '$selectedCount개 파일 선택됨 · ${settings.organizeMode.displayName}'
          : searchState.isLoading
              ? '검색 중...'
              : searchState.posts.isNotEmpty
                  ? '총 ${searchState.totalItems}건 중 ${searchState.posts.length}건'
                  : '';

      return cn.CNToolbar(
        title: '검색 & 큐',
        subtitle: subtitle,
        showsTitle: true,
        style: cn.CNToolbarStyle.unified,
        items: [
          const cn.CNToolbarSidebarToggle(),
          const cn.CNToolbarSidebarTrackingSeparator(),
          cn.CNToolbarMenu(
            id: 'organize',
            label: '폴더 정리',
            icon: const cn.CNSymbol('folder'),
            tooltip: '폴더 정리: ${settings.organizeMode.displayName}',
            showsIndicator: true,
            centered: true,
            items: [
              for (final mode in FolderOrganizeMode.values)
                cn.CNPopupMenuItem(
                  label: mode.displayName,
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
            label: '만화 검색',
            placeholder: '키워드 검색 (Batman, Saga...)',
            width: 280,
            controller: comicSearchController,
            onSubmitted: (query) {
              final trimmed = query.trim();
              if (trimmed.isEmpty) return;
              ref.read(selectionProvider.notifier).clear();
              ref.read(searchProvider.notifier).search(trimmed);
            },
          ),
          cn.CNToolbarButton(
            id: 'selectAll',
            label: allLoadedSelected ? '선택 해제' : '전체 선택',
            icon: cn.CNSymbol(
              allLoadedSelected ? 'xmark.square' : 'checkmark.square',
            ),
            tooltip: allLoadedSelected ? '전체 선택 해제' : '로드된 목록 전체 선택',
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
            label: '선택 다운로드',
            icon: const cn.CNSymbol('arrow.down.circle.fill'),
            tooltip: '선택 다운로드 ($selectedCount개 파일)',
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
                  title: '다운로드 큐 추가',
                  message: '${created.length}개 파일을 다운로드 큐에 추가했습니다.',
                  duration: const Duration(seconds: 2),
                );
              }
            },
          ),
          cn.CNToolbarButton(
            id: 'batchDownload',
            label: isBatchRunning ? '배치 진행 중' : '배치 다운로드',
            icon: const cn.CNSymbol('square.stack.3d.down.right'),
            tooltip: '현재 검색어의 모든 페이지를 자동으로 일괄 다운로드',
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
                      title: '배치 다운로드 오류',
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
        title: '다운로드 이력',
        subtitle: entries.isNotEmpty ? '총 ${entries.length}건' : '',
        showsTitle: true,
        style: cn.CNToolbarStyle.unified,
        items: [
          const cn.CNToolbarSidebarToggle(),
          const cn.CNToolbarSidebarTrackingSeparator(),
          cn.CNToolbarSearch(
            id: 'historySearch',
            label: '이력 검색',
            placeholder: '다운로드 이력 검색...',
            width: 260,
            controller: historySearchController,
            onChanged: (q) =>
                ref.read(historyFilterProvider.notifier).setFilter(q),
          ),
          cn.CNToolbarButton(
            id: 'refreshHistory',
            label: '새로고침',
            icon: const cn.CNSymbol('arrow.clockwise'),
            tooltip: '새로고침',
            centered: true,
            onPressed: () => ref.read(historyProvider.notifier).refresh(),
          ),
          cn.CNToolbarButton(
            id: 'clearHistory',
            label: '이력 비우기',
            icon: const cn.CNSymbol('trash'),
            tooltip: '이력 전체 삭제',
            enabled: entries.isNotEmpty,
            centered: true,
            onPressed: () async {
              final confirm = await showAdaptiveConfirmDialog(
                context,
                title: '이력 전체 삭제',
                message: '다운로드 완료 이력을 모두 삭제할까요? (실제 저장된 파일은 삭제되지 않습니다)',
                confirmLabel: '삭제',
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

    return const cn.CNToolbar(
      title: '설정',
      subtitle: 'GetComics Downloader',
      style: cn.CNToolbarStyle.unified,
      items: [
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
              '보관함',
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
            label: '검색 & 큐',
            badgeCount: activeCount,
            selected: selectedIndex == 0,
            onTap: () => onSelect(0),
          ),
          const SizedBox(height: 4),
          _SidebarItem(
            icon: cupertino.CupertinoIcons.clock,
            label: '다운로드 이력',
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
          ),
          const SizedBox(height: 4),
          _SidebarItem(
            icon: cupertino.CupertinoIcons.gear,
            label: '설정',
            selected: selectedIndex == 2,
            onTap: () => onSelect(2),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'macOS Native UI',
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
