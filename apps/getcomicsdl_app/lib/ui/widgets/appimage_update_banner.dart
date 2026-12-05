import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n_extensions.dart';
import '../../state/core_providers.dart';

/// Shown only in packaged AppImages with a newer, signed release.
class AppImageUpdateBanner extends ConsumerStatefulWidget {
  const AppImageUpdateBanner({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppImageUpdateBanner> createState() =>
      _AppImageUpdateBannerState();
}

class _AppImageUpdateBannerState extends ConsumerState<AppImageUpdateBanner> {
  String? _helper;
  String? _version;
  bool _installing = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final appDir = Platform.environment['APPDIR'];
    if (appDir != null &&
        Platform.environment.containsKey('GETCOMICSDL_IMAGE_ID')) {
      _helper = '$appDir/update/update.py';
      _check();
    }
  }

  Future<void> _check() async {
    try {
      final result = await Process.run('python3', [_helper!, 'check']);
      final version = result.stdout.toString().trim();
      if (mounted && result.exitCode == 0 && version.isNotEmpty) {
        setState(() => _version = version);
      } else if (result.exitCode != 0) {
        debugPrint('AppImage update check: ${result.stderr}');
      }
    } on ProcessException catch (error) {
      debugPrint('AppImage update check: $error');
    }
  }

  Future<void> _install() async {
    setState(() {
      _installing = true;
      _failed = false;
    });
    try {
      final manager = ref.read(downloadManagerProvider);
      final result = await Process.run('python3', [
        _helper!,
        'install',
        _version!,
      ]);
      if (result.exitCode != 0) {
        throw ProcessException(
          'AppImage update',
          [],
          result.stderr.toString(),
          result.exitCode,
        );
      }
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
    if (_version == null) return widget.child;
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(child: widget.child),
        MaterialBanner(
          content: Text(
            _failed ? l10n.appUpdateFailed : 'GetComicsDL $_version',
          ),
          actions: [
            if (_installing)
              const CircularProgressIndicator()
            else ...[
              TextButton(
                onPressed: () => setState(() => _version = null),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: _install,
                child: Text(l10n.installAndRestart),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
