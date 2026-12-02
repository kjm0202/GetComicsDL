import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import '../../state/selection_provider.dart';
import 'pages/history_page.dart';
import 'pages/search_page.dart';
import 'pages/settings_page.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notifications = ref.read(notificationServiceProvider);
    notifications.onInAppBanner = (event) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${event.title} — ${event.body}'),
          action: event.targetDirectory != null
              ? SnackBarAction(
                  label: '폴더 열기',
                  onPressed: () => DesktopPlatform.openFolderInFileManager(
                    event.targetDirectory!,
                  ),
                )
              : null,
        ),
      );
    };
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifications = ref.read(notificationServiceProvider);
    notifications.isAppForeground = state == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initAsync = ref.watch(appInitializedProvider);
    final tasksAsync = ref.watch(tasksProvider);
    final activeCount =
        (tasksAsync.value ?? const []).where((t) => t.status.isActive).length;

    return CallbackShortcuts(
      bindings: {
        SingleActivator(
          LogicalKeyboardKey.keyF,
          meta: Platform.isMacOS,
          control: !Platform.isMacOS,
        ): () {
          setState(() => _selectedIndex = 0);
          _searchFocusNode.requestFocus();
        },
        SingleActivator(
          LogicalKeyboardKey.keyA,
          meta: Platform.isMacOS,
          control: !Platform.isMacOS,
        ): () {
          if (_selectedIndex == 0 && !_searchFocusNode.hasFocus) {
            final posts = ref.read(searchProvider).posts;
            if (posts.isNotEmpty) {
              ref.read(selectionProvider.notifier).selectAllLoaded(posts);
            }
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: initAsync.when(
            loading: () => const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('저장소 및 다운로드 큐를 초기화하는 중...'),
                ],
              ),
            ),
            error: (err, _) => Center(child: Text('초기화 오류: $err')),
            data: (_) => Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedIndex = idx),
                  destinations: [
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: activeCount > 0,
                        label: Text('$activeCount'),
                        child: const Icon(Icons.travel_explore_outlined),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: activeCount > 0,
                        label: Text('$activeCount'),
                        child: const Icon(Icons.travel_explore),
                      ),
                      label: const Text('검색/큐'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: Text('이력'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: Text('설정'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      SearchPage(searchFocusNode: _searchFocusNode),
                      const HistoryPage(),
                      const SettingsPage(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
