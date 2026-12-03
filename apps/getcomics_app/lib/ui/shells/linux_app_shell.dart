import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart' as yaru;

import 'shell_controller.dart';

/// Linux desktop shell built on [yaru.YaruTheme] + [MaterialApp] + Yaru widgets.
class LinuxAppShell extends StatelessWidget {
  const LinuxAppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return yaru.YaruTheme(
      builder: (context, yaruTheme, child) {
        return MaterialApp(
          title: 'GetComics Downloader',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: yaruTheme.theme,
          darkTheme: yaruTheme.darkTheme,
          home: AppShellCoordinator(
            builder: (
              ctx, {
              required selectedIndex,
              required onSelectIndex,
              required activeCount,
              required pages,
            }) {
              final body = Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedIndex,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: onSelectIndex,
                    destinations: [
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: activeCount > 0,
                          label: Text('$activeCount'),
                          child: const Icon(yaru.YaruIcons.search),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: activeCount > 0,
                          label: Text('$activeCount'),
                          child: const Icon(yaru.YaruIcons.search),
                        ),
                        label: const Text('검색/큐'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(yaru.YaruIcons.clock),
                        selectedIcon: Icon(yaru.YaruIcons.clock),
                        label: Text('이력'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(yaru.YaruIcons.settings),
                        selectedIcon: Icon(yaru.YaruIcons.settings),
                        label: Text('설정'),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: IndexedStack(
                      index: selectedIndex,
                      children: pages,
                    ),
                  ),
                ],
              );

              if (Platform.isLinux) {
                return Scaffold(
                  appBar: const yaru.YaruWindowTitleBar(
                    title: Text('GetComics Downloader'),
                  ),
                  body: body,
                );
              }
              return Scaffold(body: body);
            },
          ),
        );
      },
    );
  }
}
