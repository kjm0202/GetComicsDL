import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n_extensions.dart';
import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import '../../state/selection_provider.dart';
import '../adaptive/adaptive.dart';
import '../pages/history_page.dart';
import '../pages/search_page.dart';
import '../pages/settings_page.dart';
import '../platform_style.dart';

/// Shared lifecycle, shortcut, initialization, and page-stack coordinator
/// used by the macOS, Windows, and Linux native shells.
class AppShellCoordinator extends ConsumerStatefulWidget {
  const AppShellCoordinator({
    super.key,
    required this.builder,
    this.onFocusSearch,
  });

  final VoidCallback? onFocusSearch;

  final Widget Function(
    BuildContext context, {
    required int selectedIndex,
    required ValueChanged<int> onSelectIndex,
    required int activeCount,
    required List<Widget> pages,
    required FocusNode searchFocusNode,
  }) builder;

  @override
  ConsumerState<AppShellCoordinator> createState() =>
      _AppShellCoordinatorState();
}

class _AppShellCoordinatorState extends ConsumerState<AppShellCoordinator>
    with WidgetsBindingObserver {
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notifications = ref.read(notificationServiceProvider);
    notifications.onInAppBanner = (event) {
      if (!mounted) return;
      showAdaptiveBanner(
        context,
        title: event.title,
        message: event.body,
        actionLabel:
            event.targetDirectory != null ? context.l10n.openFolderAction : null,
        onAction: event.targetDirectory != null
            ? () => DesktopPlatform.openFolderInFileManager(
                  event.targetDirectory!,
                )
            : null,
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
    final selectedIndex = ref.watch(selectedTabProvider);
    final activeCount =
        (tasksAsync.value ?? const []).where((t) => t.status.isActive).length;
    final palette = AdaptivePalette.of(context);

    final pages = [
      SearchPage(searchFocusNode: _searchFocusNode),
      const HistoryPage(),
      const SettingsPage(),
    ];

    return CallbackShortcuts(
      bindings: {
        SingleActivator(
          LogicalKeyboardKey.keyF,
          meta: Platform.isMacOS,
          control: !Platform.isMacOS,
        ): () {
          ref.read(selectedTabProvider.notifier).select(0);
          if (widget.onFocusSearch != null) {
            widget.onFocusSearch!();
          } else if (selectedIndex != 0 && UiStyleScope.of(context) == UiStyle.linux) {
            // The IndexedStack enables focus after the search tab is visible.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && ref.read(selectedTabProvider) == 0) {
                _searchFocusNode.requestFocus();
              }
            });
          } else {
            _searchFocusNode.requestFocus();
          }
        },
        SingleActivator(
          LogicalKeyboardKey.keyA,
          meta: Platform.isMacOS,
          control: !Platform.isMacOS,
        ): () {
          if (selectedIndex == 0 && !_searchFocusNode.hasFocus) {
            final posts = ref.read(searchProvider).posts;
            if (posts.isNotEmpty) {
              ref.read(selectionProvider.notifier).selectAllLoaded(posts);
            }
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: initAsync.when(
          loading: () => ColoredBox(
            color: palette.background,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const cupertino.CupertinoActivityIndicator(radius: 14),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.initializingMessage,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: palette.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          error: (err, _) => ColoredBox(
            color: palette.background,
            child: Center(
              child: Text(
                context.l10n.initializationError('$err'),
                style: TextStyle(
                  color: palette.error,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
          data: (_) => widget.builder(
            context,
            selectedIndex: selectedIndex,
            onSelectIndex: (idx) =>
                ref.read(selectedTabProvider.notifier).select(idx),
            activeCount: activeCount,
            pages: pages,
            searchFocusNode: _searchFocusNode,
          ),
        ),
      ),
    );
  }
}
