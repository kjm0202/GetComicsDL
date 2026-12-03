import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show DefaultMaterialLocalizations;
import 'package:window_manager/window_manager.dart';

import '../../state/search_provider.dart';
import 'shell_controller.dart';

class WindowsAppShell extends StatelessWidget {
  const WindowsAppShell({super.key, this.window});

  final WindowManager? window;

  @override
  Widget build(BuildContext context) {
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
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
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

  Widget _buildSearchBox({required bool loading, required bool compact}) {
    return fluent.TextBox(
      controller: _controller,
      focusNode: widget.searchFocusNode,
      placeholder: compact ? '만화 검색' : '제목 또는 키워드',
      textInputAction: TextInputAction.search,
      onSubmitted: _submit,
      prefixMode: fluent.OverlayVisibilityMode.editing,
      prefix: fluent.Tooltip(
        message: '검색어 지우기',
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
            ? const Icon(
                fluent.FluentIcons.search,
                size: 13,
                semanticLabel: '검색',
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(fluent.FluentIcons.search, size: 13),
                  SizedBox(width: 4),
                  Text('검색'),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final window = widget.window;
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
            title: const Text('검색/큐'),
            infoBadge: widget.activeCount > 0
                ? fluent.InfoBadge(source: Text('${widget.activeCount}'))
                : null,
            body: const SizedBox.shrink(),
          ),
          fluent.PaneItem(
            icon: const Icon(fluent.FluentIcons.history),
            title: const Text('이력'),
            body: const SizedBox.shrink(),
          ),
          fluent.PaneItem(
            icon: const Icon(fluent.FluentIcons.settings),
            title: const Text('설정'),
            body: const SizedBox.shrink(),
          ),
        ],
      ),
      paneBodyBuilder: (item, body) =>
          IndexedStack(index: widget.selectedIndex, children: widget.pages),
    );
  }
}
