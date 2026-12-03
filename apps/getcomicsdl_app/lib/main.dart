import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'package:yaru/yaru.dart' as yaru;

import 'ui/platform_style.dart';
import 'ui/shells/linux_app_shell.dart';
import 'ui/shells/macos_app_shell.dart';
import 'ui/shells/windows_app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux) {
    try {
      await yaru.YaruWindowTitleBar.ensureInitialized();
    } catch (_) {}
  }
  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
  }
  runApp(
    ProviderScope(
      child: GetComicsApp(
        windowsWindow: Platform.isWindows ? windowManager : null,
      ),
    ),
  );
}

class GetComicsApp extends ConsumerWidget {
  const GetComicsApp({super.key, this.windowsWindow});

  final WindowManager? windowsWindow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = kDebugMode
        ? ref.watch(uiStyleProvider)
        : UiStyle.detectDefault();
    return UiStyleScope(
      style: style,
      child: switch (style) {
        UiStyle.macos => const MacosAppShell(),
        UiStyle.windows => WindowsAppShell(window: windowsWindow),
        UiStyle.linux => const LinuxAppShell(),
      },
    );
  }
}
