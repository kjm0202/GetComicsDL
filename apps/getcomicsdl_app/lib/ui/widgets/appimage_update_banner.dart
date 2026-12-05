import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n_extensions.dart';
import '../../state/core_providers.dart';
import '../../state/update_providers.dart';

/// Shown only in packaged AppImages with a newer, signed release.
class AppImageUpdateBanner extends ConsumerStatefulWidget {
  const AppImageUpdateBanner({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppImageUpdateBanner> createState() =>
      _AppImageUpdateBannerState();
}

class _AppImageUpdateBannerState extends ConsumerState<AppImageUpdateBanner> {
  bool _installing = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(desktopUpdatesProvider).isAppImage) _checkOnLaunch();
  }

  Future<void> _checkOnLaunch() async {
    try {
      await ref.read(appInitializedProvider.future);
      if (mounted && ref.read(settingsProvider).checkForAppImageUpdates) {
        await ref.read(updateCheckProvider.notifier).check();
      }
    } catch (error) {
      debugPrint('AppImage update check: $error');
    }
  }

  Future<void> _install(String version) async {
    setState(() {
      _installing = true;
      _failed = false;
    });
    try {
      final manager = ref.read(downloadManagerProvider);
      await ref.read(desktopUpdatesProvider).installAppImage(version);
      await manager.pauseAll();
      exit(75); // AppRun relaunches the replacement after the runner exits.
    } catch (error) {
      debugPrint('AppImage update: $error');
      if (mounted) {
        setState(() {
          _failed = true;
          _installing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(updateCheckProvider);
    if (version == null) return widget.child;
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(child: widget.child),
        MaterialBanner(
          content: Text(
            _failed ? l10n.appUpdateFailed : 'GetComicsDL $version',
          ),
          actions: [
            if (_installing)
              const CircularProgressIndicator()
            else ...[
              TextButton(
                onPressed: ref.read(updateCheckProvider.notifier).dismiss,
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => _install(version),
                child: Text(l10n.installAndRestart),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
