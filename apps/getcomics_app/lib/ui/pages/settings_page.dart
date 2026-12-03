import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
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
          _SectionHeader(title: 'UI 스타일 (플랫폼 네이티브 테마)'),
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
                        '데스크톱 UI 툴킷',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'macOS(Cupertino Native) / Windows(Fluent UI) / Linux(Yaru) 스타일을 실시간 전환할 수 있습니다',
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
        _SectionHeader(title: '저장 경로 및 파일 정리'),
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
                          '기본 저장 폴더',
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
                    label: '폴더 선택',
                    icon: cupertino.CupertinoIcons.folder_open,
                    sfSymbol: 'folder',
                    variant: AdaptiveButtonVariant.outlined,
                    onPressed: () async {
                      final picked =
                          await DesktopPlatform.pickDownloadDirectory(
                        initialDirectory: settings.downloadDirectory,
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
                      '폴더 자동 정리 규칙',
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
                          label: mode.displayName,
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
                      '중복 파일 처리',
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
                          label: policy.displayName,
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
        _SectionHeader(title: '고속 멀티 커넥션 다운로드'),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _SliderRow(
                title: '동시 다운로드 파일 수: ${settings.maxConcurrentFiles}개',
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
                title: '파일당 분할 커넥션(스레드) 수: ${settings.segmentsPerFile}개',
                subtitle:
                    'Range 206 지원 서버에서 파일을 분할 병렬 다운로드합니다 (429 발생 시 자동 단일 전환)',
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
                title:
                    '분할 다운로드 최소 파일 크기: ${settings.minSegmentedBytes ~/ (1024 * 1024)} MB',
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
                title: '앱 시작 시 중단된 다운로드 자동 재개',
                value: settings.autoResumeOnStartup,
                onChanged: (val) => notifier.update(
                  settings.copyWith(autoResumeOnStartup: val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: '다운로드 완료 알림'),
        const SizedBox(height: 10),
        AdaptiveCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '알림 방식',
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
                        AdaptiveDropdownOption(value: m, label: m.displayName),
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
                title: '실패/DMCA 항목도 알림에 포함',
                value: settings.notifyOnFailure,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notifyOnFailure: val),
                ),
              ),
              const SizedBox(height: 10),
              _SwitchRow(
                title: '창이 백그라운드일 때만 OS 알림 표시 (포커스 시 인앱 배너)',
                value: settings.notifyOnlyWhenBackground,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notifyOnlyWhenBackground: val),
                ),
              ),
              const SizedBox(height: 10),
              _SwitchRow(
                title: '알림음 재생',
                value: settings.notificationSound,
                onChanged: (val) => notifier.update(
                  settings.copyWith(notificationSound: val),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: AdaptiveButton(
                  label: '테스트 알림 보내기',
                  icon: cupertino.CupertinoIcons.bell,
                  sfSymbol: 'bell.badge',
                  variant: AdaptiveButtonVariant.outlined,
                  onPressed: () {
                    ref.read(notificationServiceProvider).showEvent(
                          DownloadNotificationEvent(
                            title: 'GetComics Downloader 테스트 알림',
                            body: '다운로드 완료 OS 알림이 정상 작동합니다.',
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
        _SectionHeader(title: '미러 우선순위 (드래그하여 순서 변경)'),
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
