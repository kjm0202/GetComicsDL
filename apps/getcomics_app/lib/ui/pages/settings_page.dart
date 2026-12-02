import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';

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
    final theme = Theme.of(context);

    final orderedSupported = [
      for (final h in settings.mirrorPriorityOrder)
        if (_editableHosts.contains(h)) h,
      for (final h in _editableHosts)
        if (!settings.mirrorPriorityOrder.contains(h)) h,
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '저장 경로 및 파일 정리',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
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
                          const Text(
                            '기본 저장 폴더',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(settings.downloadDirectory),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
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
                      icon: const Icon(Icons.folder_open),
                      label: const Text('폴더 선택'),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '폴더 자동 정리 규칙',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DropdownButton<FolderOrganizeMode>(
                      value: settings.organizeMode,
                      items: [
                        for (final mode in FolderOrganizeMode.values)
                          DropdownMenuItem(
                            value: mode,
                            child: Text(mode.displayName),
                          ),
                      ],
                      onChanged: (mode) {
                        if (mode != null) {
                          notifier.update(
                            settings.copyWith(organizeMode: mode),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '중복 파일 처리',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DropdownButton<DuplicatePolicy>(
                      value: settings.duplicatePolicy,
                      items: [
                        for (final policy in DuplicatePolicy.values)
                          DropdownMenuItem(
                            value: policy,
                            child: Text(policy.displayName),
                          ),
                      ],
                      onChanged: (policy) {
                        if (policy != null) {
                          notifier.update(
                            settings.copyWith(duplicatePolicy: policy),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '고속 멀티 커넥션 다운로드',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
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
                _SliderRow(
                  title: '파일당 분할 커넥션(스레드) 수: ${settings.segmentsPerFile}개',
                  subtitle: 'Range 206 지원 서버에서 파일을 분할 병렬 다운로드합니다 (429 발생 시 자동 단일 전환)',
                  value: settings.segmentsPerFile.toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 7,
                  onChanged: (v) => notifier.update(
                    settings.copyWith(segmentsPerFile: v.round()),
                  ),
                ),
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('앱 시작 시 중단된 다운로드 자동 재개'),
                  value: settings.autoResumeOnStartup,
                  onChanged: (val) => notifier.update(
                    settings.copyWith(autoResumeOnStartup: val),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '다운로드 완료 알림',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '알림 방식',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DropdownButton<NotificationMode>(
                      value: settings.notificationMode,
                      items: [
                        for (final m in NotificationMode.values)
                          DropdownMenuItem(value: m, child: Text(m.displayName)),
                      ],
                      onChanged: (m) {
                        if (m != null) {
                          notifier.update(
                            settings.copyWith(notificationMode: m),
                          );
                        }
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('실패/DMCA 항목도 알림에 포함'),
                  value: settings.notifyOnFailure,
                  onChanged: (val) => notifier.update(
                    settings.copyWith(notifyOnFailure: val),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('창이 백그라운드일 때만 OS 알림 표시 (포커스 시 인앱 배너)'),
                  value: settings.notifyOnlyWhenBackground,
                  onChanged: (val) => notifier.update(
                    settings.copyWith(notifyOnlyWhenBackground: val),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('알림음 재생'),
                  value: settings.notificationSound,
                  onChanged: (val) => notifier.update(
                    settings.copyWith(notificationSound: val),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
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
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('테스트 알림 보내기'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '미러 우선순위 (드래그하여 순서 변경)',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Card(
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orderedSupported.length,
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex--;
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
              return ListTile(
                key: ValueKey(host),
                leading: Text('${index + 1}'),
                title: Text(host.displayName),
              );
            },
          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (subtitle != null)
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        Slider(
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
