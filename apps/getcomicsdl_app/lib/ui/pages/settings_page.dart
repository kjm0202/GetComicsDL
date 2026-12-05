import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../l10n/l10n_extensions.dart';
import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../../state/update_providers.dart';
import '../adaptive/adaptive.dart';
import '../platform_style.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const _editableHosts = [
    MirrorHost.mainServer,
    MirrorHost.mirrorServer,
    MirrorHost.pixeldrain,
    MirrorHost.mediafire,
    MirrorHost.mega,
    MirrorHost.goFile,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    final selectedLanguage = AppLanguageOption.fromLanguageCode(
      settings.languageCode,
    );

    final orderedSupported = [
      for (final h in settings.mirrorPriorityOrder)
        if (_editableHosts.contains(h)) h,
      for (final h in _editableHosts)
        if (!settings.mirrorPriorityOrder.contains(h)) h,
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (kDebugMode) ...[
          _SectionHeader(title: l10n.settingsUiStyleSection),
          const SizedBox(height: 10),
          AdaptiveCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsDesktopToolkitTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.settingsDesktopToolkitSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AdaptiveDropdown<UiStyle>(
                  value: ref.watch(uiStyleProvider),
                  options: [
                    for (final s in UiStyle.values)
                      AdaptiveDropdownOption(value: s, label: s.displayName),
                  ],
                  onChanged: (next) {
                    ref.read(uiStyleProvider.notifier).setStyle(next);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        _SectionHeader(title: l10n.settingsLanguageSection),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsAppLanguageTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.settingsAppLanguageSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AdaptiveDropdown<AppLanguageOption>(
                key: const ValueKey('language_dropdown'),
                value: selectedLanguage,
                options: [
                  for (final option in AppLanguageOption.values)
                    AdaptiveDropdownOption(
                      value: option,
                      label: option.localizedName(l10n),
                    ),
                ],
                onChanged: (next) {
                  if (next == AppLanguageOption.system) {
                    notifier.update(settings.copyWith(clearLanguageCode: true));
                  } else {
                    notifier.update(
                      settings.copyWith(languageCode: next.languageCode),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _UpdateSettings(),
        const SizedBox(height: 24),
        _SectionHeader(title: l10n.settingsStorageSection),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsDefaultFolder,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          settings.downloadDirectory,
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AdaptiveButton(
                    label: l10n.settingsChooseFolder,
                    icon: cupertino.CupertinoIcons.folder_open,
                    sfSymbol: 'folder',
                    variant: AdaptiveButtonVariant.outlined,
                    onPressed: () async {
                      final picked =
                          await DesktopPlatform.pickDownloadDirectory(
                        initialDirectory: settings.downloadDirectory,
                        confirmButtonText: l10n.settingsSelectThisFolder,
                      );
                      if (picked != null && picked.isNotEmpty) {
                        await notifier.update(
                          settings.copyWith(downloadDirectory: picked),
                        );
                      }
                    },
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: AdaptiveDivider(),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsFolderOrganizeRule,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  AdaptiveDropdown<FolderOrganizeMode>(
                    value: settings.organizeMode,
                    options: [
                      for (final mode in FolderOrganizeMode.values)
                        AdaptiveDropdownOption(
                          value: mode,
                          label: mode.localizedName(l10n),
                        ),
                    ],
                    onChanged: (mode) {
                      notifier.update(settings.copyWith(organizeMode: mode));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsDuplicatePolicy,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  AdaptiveDropdown<DuplicatePolicy>(
                    value: settings.duplicatePolicy,
                    options: [
                      for (final policy in DuplicatePolicy.values)
                        AdaptiveDropdownOption(
                          value: policy,
                          label: policy.localizedName(l10n),
                        ),
                    ],
                    onChanged: (policy) {
                      notifier.update(
                        settings.copyWith(duplicatePolicy: policy),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: l10n.settingsMultiConnSection),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _SliderRow(
                title: l10n.settingsMaxConcurrentFiles(
                  settings.maxConcurrentFiles,
                ),
                value: settings.maxConcurrentFiles.toDouble(),
                min: 1,
                max: 6,
                divisions: 5,
                onChanged: (v) => notifier.update(
                  settings.copyWith(maxConcurrentFiles: v.round()),
                ),
              ),
              const SizedBox(height: 8),
              _SliderRow(
                title: l10n.settingsSegmentsPerFile(settings.segmentsPerFile),
                subtitle: l10n.settingsSegmentsSubtitle,
                value: settings.segmentsPerFile.toDouble(),
                min: 1,
                max: 8,
                divisions: 7,
                onChanged: (v) => notifier.update(
                  settings.copyWith(segmentsPerFile: v.round()),
                ),
              ),
              const SizedBox(height: 8),
              _SliderRow(
                title: l10n.settingsMinSegmentedMb(
                  settings.minSegmentedBytes ~/ (1024 * 1024),
                ),
                value: (settings.minSegmentedBytes ~/ (1024 * 1024))
                    .clamp(1, 50)
                    .toDouble(),
                min: 1,
                max: 50,
                divisions: 49,
                onChanged: (v) => notifier.update(
                  settings.copyWith(
                    minSegmentedBytes: v.round() * 1024 * 1024,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: AdaptiveDivider(),
              ),
              _SwitchRow(
                title: l10n.settingsAutoResumeOnStartup,
                value: settings.autoResumeOnStartup,
                onChanged: (val) => notifier.update(
                  settings.copyWith(autoResumeOnStartup: val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: l10n.settingsNotificationSection),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsNotificationMode,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  AdaptiveDropdown<NotificationMode>(
                    value: settings.notificationMode,
                    options: [
                      for (final m in NotificationMode.values)
                        AdaptiveDropdownOption(
                          value: m,
                          label: m.localizedName(l10n),
                        ),
                    ],
                    onChanged: (m) {
                      notifier.update(
                        settings.copyWith(notificationMode: m),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SwitchRow(
                title: l10n.settingsNotifyOnFailure,
                value: settings.notifyOnFailure,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notifyOnFailure: val),
                ),
              ),
              const SizedBox(height: 10),
              _SwitchRow(
                title: l10n.settingsNotifyOnlyBackground,
                value: settings.notifyOnlyWhenBackground,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notifyOnlyWhenBackground: val),
                ),
              ),
              const SizedBox(height: 10),
              _SwitchRow(
                title: l10n.settingsNotificationSound,
                value: settings.notificationSound,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notificationSound: val),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: AdaptiveButton(
                  label: l10n.settingsSendTestNotification,
                  icon: cupertino.CupertinoIcons.bell,
                  sfSymbol: 'bell.badge',
                  variant: AdaptiveButtonVariant.outlined,
                  onPressed: () {
                    ref.read(notificationServiceProvider).showEvent(
                          DownloadNotificationEvent(
                            title: l10n.testNotificationTitle,
                            body: l10n.testNotificationBody,
                            targetDirectory: settings.downloadDirectory,
                            playSound: settings.notificationSound,
                          ),
                          forceOsNotification: true,
                        );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: l10n.settingsMirrorPrioritySection),
        const SizedBox(height: 10),
        AdaptiveCard(
          child: material.Material(
            type: material.MaterialType.transparency,
            child: material.ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orderedSupported.length,
              onReorderItem: (oldIndex, newIndex) {
                final next = List<MirrorHost>.from(orderedSupported);
                final item = next.removeAt(oldIndex);
                next.insert(newIndex, item);
                final full = <MirrorHost>[
                  ...next,
                  for (final h in settings.mirrorPriorityOrder)
                    if (!next.contains(h)) h,
                ];
                notifier.update(settings.copyWith(mirrorPriorityOrder: full));
              },
              itemBuilder: (context, index) {
                final host = orderedSupported[index];
                return material.ListTile(
                  key: ValueKey(host),
                  leading: Text(
                    '${index + 1}',
                    style: TextStyle(color: palette.textSecondary),
                  ),
                  title: Text(
                    host.displayName,
                    style: TextStyle(color: palette.textPrimary),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _UpdateSettings extends ConsumerStatefulWidget {
  const _UpdateSettings();

  @override
  ConsumerState<_UpdateSettings> createState() => _UpdateSettingsState();
}

class _UpdateSettingsState extends ConsumerState<_UpdateSettings> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;
  bool _failed = false;
  bool _upToDate = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (ref.read(desktopUpdatesProvider).available) {
      ref.invalidate(updatePreferencesProvider);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
      _upToDate = false;
    });
    try {
      await action();
    } catch (error) {
      debugPrint('Update settings: $error');
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final updates = ref.watch(desktopUpdatesProvider);
    final preferences = updates.available
        ? ref.watch(updatePreferencesProvider)
        : null;
    final value = preferences?.value;
    ref.listen(selectedTabProvider, (_, next) {
      if (next == 2) _refresh();
    });
    final message = !updates.available
        ? l10n.updatesUnavailable
        : (_failed || (preferences?.hasError ?? false))
        ? l10n.updateSettingsError
        : _upToDate
        ? l10n.upToDate
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: l10n.softwareUpdates),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (value != null) ...[
                _SwitchRow(
                  title: l10n.autoCheckUpdates,
                  value: value.checks,
                  onChanged: (enabled) => _run(() async {
                    if (updates.isAppImage) {
                      final next = ref
                          .read(settingsProvider)
                          .copyWith(checkForAppImageUpdates: enabled);
                      await ref.read(settingsProvider.notifier).update(next);
                    } else {
                      await updates.setNativeChecks(enabled);
                    }
                    if (mounted) _refresh();
                  }),
                ),
                if (value.checks && value.downloads != null) ...[
                  const SizedBox(height: 10),
                  _SwitchRow(
                    title: l10n.autoDownloadUpdates,
                    value: value.downloads!,
                    onChanged: (enabled) => _run(() async {
                      await updates.setDownloads(enabled);
                      if (mounted) _refresh();
                    }),
                  ),
                ],
                const SizedBox(height: 12),
              ],
              AdaptiveButton(
                label: l10n.checkUpdatesNow,
                onPressed: updates.available && !_busy
                    ? () => _run(() async {
                        final version = await ref
                            .read(updateCheckProvider.notifier)
                            .check();
                        _upToDate = updates.isAppImage && version == null;
                      })
                    : null,
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: AdaptivePalette.of(context).textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: palette.textPrimary,
        decoration: TextDecoration.none,
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: palette.textPrimary,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        const SizedBox(width: 12),
        AdaptiveSwitch(
          value: value,
          onChanged: onChanged,
          semanticLabel: title,
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
            decoration: TextDecoration.none,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 12,
              color: palette.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
        ],
        const SizedBox(height: 4),
        AdaptiveSlider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
