import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart' as yaru;

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../state/core_providers.dart';
import '../widgets/appimage_update_banner.dart';
import 'shell_controller.dart';

/// Linux desktop shell built on [yaru.YaruTheme] + [MaterialApp] + Yaru widgets.
class LinuxAppShell extends ConsumerWidget {
  const LinuxAppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrideLocale = ref.watch(appLocaleProvider);

    return yaru.YaruTheme(
      builder: (context, yaruTheme, child) {
        return MaterialApp(
          title: 'GetComicsDL',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: yaruTheme.theme,
          darkTheme: yaruTheme.darkTheme,
          locale: overrideLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localeListResolutionCallback: appLocaleListResolutionCallback,
          localizationsDelegates: baseAppLocalizationDelegates,
          home: AppShellCoordinator(
            builder: (
              ctx, {
              required selectedIndex,
              required onSelectIndex,
              required activeCount,
              required pages,
              required searchFocusNode,
            }) {
              final l10n = ctx.l10n;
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
                        label: Text(l10n.navSearchQueueShort),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(yaru.YaruIcons.clock),
                        selectedIcon: const Icon(yaru.YaruIcons.clock),
                        label: Text(l10n.navHistoryShort),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(yaru.YaruIcons.settings),
                        selectedIcon: const Icon(yaru.YaruIcons.settings),
                        label: Text(l10n.navSettings),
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
                    title: Text('GetComicsDL'),
                  ),
                  body: AppImageUpdateBanner(child: body),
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
