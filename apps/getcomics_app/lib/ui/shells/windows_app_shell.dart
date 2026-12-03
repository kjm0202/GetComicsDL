import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:cupertino_ui/cupertino_ui.dart' show DefaultCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show DefaultMaterialLocalizations;

import 'shell_controller.dart';

/// Windows desktop shell built on [fluent.FluentApp] + [fluent.NavigationView].
class WindowsAppShell extends StatelessWidget {
  const WindowsAppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return fluent.FluentApp(
      title: 'GetComics Downloader',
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
        builder: (
          ctx, {
          required selectedIndex,
          required onSelectIndex,
          required activeCount,
          required pages,
        }) {
          return fluent.NavigationView(
            titleBar: const fluent.TitleBar(
              title: Text('GetComics Downloader'),
            ),
            pane: fluent.NavigationPane(
              selected: selectedIndex,
              onChanged: onSelectIndex,
              displayMode: fluent.PaneDisplayMode.compact,
              items: [
                fluent.PaneItem(
                  icon: const Icon(fluent.FluentIcons.search),
                  title: const Text('검색/큐'),
                  infoBadge: activeCount > 0
                      ? fluent.InfoBadge(source: Text('$activeCount'))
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
            paneBodyBuilder: (item, body) => IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          );
        },
      ),
    );
  }
}
