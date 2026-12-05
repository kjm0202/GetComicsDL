import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/desktop_updates.dart';
import 'core_providers.dart';

final desktopUpdatesProvider = Provider((ref) => DesktopUpdates());

final updateInitializationProvider = FutureProvider<void>((ref) {
  return ref
      .watch(desktopUpdatesProvider)
      .initialize(() => ref.read(downloadManagerProvider).pauseAll());
});

final updatePreferencesProvider = FutureProvider<UpdatePreferences>((
  ref,
) async {
  final updates = ref.watch(desktopUpdatesProvider);
  if (updates.isAppImage) {
    final checks = ref.watch(
      settingsProvider.select((s) => s.checkForAppImageUpdates),
    );
    return (checks: checks, downloads: null);
  }
  if (Platform.isMacOS) {
    sparkleSettingsChannel.setMethodCallHandler((call) async {
      if (call.method == 'changed') ref.invalidateSelf();
    });
    ref.onDispose(() => sparkleSettingsChannel.setMethodCallHandler(null));
  }
  await ref.watch(updateInitializationProvider.future);
  return updates.readNativePreferences();
});

/// Both the manual check and the launch check feed the same install banner.
final updateCheckProvider = NotifierProvider<UpdateCheck, String?>(
  UpdateCheck.new,
);

class UpdateCheck extends Notifier<String?> {
  Future<String?>? _pending;

  @override
  String? build() => null;

  void dismiss() => state = null;

  Future<String?> check() =>
      _pending ??= _check().whenComplete(() => _pending = null);

  Future<String?> _check() async {
    final updates = ref.read(desktopUpdatesProvider);
    await ref.read(updateInitializationProvider.future);
    final version = await updates.check();
    state = version;
    return version;
  }
}
