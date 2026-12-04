import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../state/core_providers.dart';
import '../../state/search_provider.dart';
import 'shell_controller.dart';

class WindowsAppShell extends ConsumerWidget {
  const WindowsAppShell({super.key, this.window});

  final WindowManager? window;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrideLocale = ref.watch(appLocaleProvider);

    return fluent.FluentApp(
      title: 'GetComicsDL',
      debugShowCheckedModeBanner: false,
      themeMode: fluent.ThemeMode.system,
      theme: fluent.FluentThemeData(
        brightness: Brightness.light,
        accentColor: fluent.Colors.blue,
      ),
      darkTheme: fluent.FluentThemeData(
        brightness: Brightness.dark,
        accentColor: fluent.Colors.blue,
      ),
      locale: overrideLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: appLocaleListResolutionCallback,
      localizationsDelegates: const [
        fluent.FluentLocalizations.delegate,
        ...baseAppLocalizationDelegates,
      ],
      home: AppShellCoordinator(
        builder:
            (
              context, {
              required selectedIndex,
              required onSelectIndex,
              required activeCount,
              required pages,
              required searchFocusNode,
            }) => _WindowsNavigation(
              window: window,
              selectedIndex: selectedIndex,
              onSelectIndex: onSelectIndex,
              activeCount: activeCount,
              pages: pages,
              searchFocusNode: searchFocusNode,
            ),
      ),
    );
  }
}

class _WindowsNavigation extends ConsumerStatefulWidget {
  const _WindowsNavigation({
    required this.window,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.activeCount,
    required this.pages,
    required this.searchFocusNode,
  });

  final WindowManager? window;
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final int activeCount;
  final List<Widget> pages;
  final FocusNode searchFocusNode;

  @override
  ConsumerState<_WindowsNavigation> createState() => _WindowsNavigationState();
}

class _WindowsNavigationState extends ConsumerState<_WindowsNavigation> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_handleFind);
    final window = widget.window;
    if (window != null) {
      // Keep room for the caption buttons and the title bar's drag region.
      unawaited(window.setMinimumSize(const Size(540, 400)));
      unawaited(window.setTitleBarStyle(TitleBarStyle.hidden));
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handleFind);
    final window = widget.window;
    if (window != null) {
      // Restore the system frame when switching shells in the debug style picker.
      unawaited(window.setTitleBarStyle(TitleBarStyle.normal));
      unawaited(window.setMinimumSize(Size.zero));
    }
    _controller.dispose();
    super.dispose();
  }

  KeyEventResult _handleFind(KeyEvent event) {
    const find = SingleActivator(LogicalKeyboardKey.keyF, control: true);
    if (!find.accepts(event, HardwareKeyboard.instance) ||
        ModalRoute.isCurrentOf(context) != true) {
      return KeyEventResult.ignored;
    }
    // Handle Find before the focused text box processes editing shortcuts.
    widget.onSelectIndex(0);
    widget.searchFocusNode.requestFocus();
    return KeyEventResult.handled;
  }

  void _submit(String text) {
    if (text.trim().isEmpty || ref.read(searchProvider).isLoading) return;
    widget.onSelectIndex(0);
    ref.read(searchProvider.notifier).search(text);
  }

  Widget _buildSearchBox(
    AppLocalizations l10n, {
    required bool loading,
    required bool compact,
  }) {
    return fluent.TextBox(
      controller: _controller,
      focusNode: widget.searchFocusNode,
      placeholder: compact
          ? l10n.searchComicsPlaceholder
          : l10n.searchTitleOrKeywordPlaceholder,
      textInputAction: TextInputAction.search,
      onSubmitted: _submit,
      prefixMode: fluent.OverlayVisibilityMode.editing,
      prefix: fluent.Tooltip(
        message: l10n.clearSearchTooltip,
        child: fluent.IconButton(
          icon: const Icon(fluent.FluentIcons.clear, size: 12),
          onPressed: () {
            _controller.clear();
            widget.searchFocusNode.requestFocus();
          },
        ),
      ),
      suffix: fluent.IconButton(
        onPressed: loading ? null : () => _submit(_controller.text),
        icon: compact
            ? Icon(
                fluent.FluentIcons.search,
                size: 13,
                semanticLabel: l10n.searchButton,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(fluent.FluentIcons.search, size: 13),
                  const SizedBox(width: 4),
                  Text(l10n.searchButton),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final window = widget.window;
    final l10n = context.l10n;
    final loading = ref.watch(
      searchProvider.select((state) => state.isLoading),
    );
    return fluent.NavigationView(
      titleBar: fluent.TitleBar(
        icon: GestureDetector(
          onTap: window?.popUpWindowMenu,
          child: Image.asset('assets/app_icon.png', width: 16, height: 16),
        ),
        title: const Text('GetComicsDL'),
        content: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360, maxHeight: 32),
            child: LayoutBuilder(
              builder: (context, constraints) => _buildSearchBox(
                l10n,
                loading: loading,
                compact: constraints.maxWidth < 180,
              ),
            ),
          ),
        ),
        captionControls: window == null
            ? null
            : SizedBox(
                width: 154,
                child: WindowCaption(
                  brightness: fluent.FluentTheme.of(context).brightness,
                  backgroundColor: fluent.Colors.transparent,
                ),
              ),
        onDragStarted: window?.startDragging,
        onDoubleTap: window == null
            ? null
            : () async {
                if (await window.isMaximized()) {
                  await window.unmaximize();
                } else {
                  await window.maximize();
                }
              },
      ),
      pane: fluent.NavigationPane(
        selected: widget.selectedIndex,
        onChanged: widget.onSelectIndex,
        displayMode: fluent.PaneDisplayMode.compact,
        items: [
          fluent.PaneItem(
            icon: const Icon(fluent.FluentIcons.search),
            title: Text(l10n.navSearchQueueShort),
            infoBadge: widget.activeCount > 0
                ? fluent.InfoBadge(source: Text('${widget.activeCount}'))
                : null,
            body: const SizedBox.shrink(),
          ),
          fluent.PaneItem(
            icon: const Icon(fluent.FluentIcons.history),
            title: Text(l10n.navHistoryShort),
            body: const SizedBox.shrink(),
          ),
          fluent.PaneItem(
            icon: const Icon(fluent.FluentIcons.settings),
            title: Text(l10n.navSettings),
            body: const SizedBox.shrink(),
          ),
        ],
      ),
      paneBodyBuilder: (item, body) =>
          IndexedStack(index: widget.selectedIndex, children: widget.pages),
    );
  }
}
