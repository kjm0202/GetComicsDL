import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../adaptive/adaptive.dart';
import '../formatters.dart';
import '../platform_style.dart';
import '../shells/macos_app_shell.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _filterController = TextEditingController();

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(historyProvider);
    final filter = ref.watch(historyFilterProvider);
    final palette = AdaptivePalette.of(context);
    final style = UiStyleScope.of(context);
    final hasNativeWindowToolbar =
        style == UiStyle.macos && useMacosNativeWindowToolbar;

    final q = filter.trim().toLowerCase();
    final filtered = q.isEmpty
        ? entries
        : entries
            .where(
              (e) =>
                  e.fileName.toLowerCase().contains(q) ||
                  e.postTitle.toLowerCase().contains(q) ||
                  (e.searchQuery?.toLowerCase().contains(q) ?? false),
            )
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!hasNativeWindowToolbar)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.background,
              border: Border(bottom: BorderSide(color: palette.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AdaptiveSearchField(
                    controller: _filterController,
                    placeholder: '다운로드 이력 검색...',
                    onChanged: (val) =>
                        ref.read(historyFilterProvider.notifier).setFilter(val),
                    onClear: () =>
                        ref.read(historyFilterProvider.notifier).clear(),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '총 ${filtered.length}건',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(width: 8),
                AdaptiveIconButton(
                  tooltip: '새로고침',
                  onPressed: () => ref.read(historyProvider.notifier).refresh(),
                  icon: cupertino.CupertinoIcons.refresh,
                ),
                if (entries.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  AdaptiveButton(
                    label: '이력 비우기',
                    icon: cupertino.CupertinoIcons.trash,
                    sfSymbol: 'trash',
                    variant: AdaptiveButtonVariant.text,
                    onPressed: () async {
                      final confirm = await showAdaptiveConfirmDialog(
                        context,
                        title: '이력 전체 삭제',
                        message:
                            '다운로드 완료 이력을 모두 삭제할까요? (실제 저장된 파일은 삭제되지 않습니다)',
                        confirmLabel: '삭제',
                        destructive: true,
                      );
                      if (confirm) {
                        await ref.read(historyProvider.notifier).clearAll();
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    '다운로드 완료 이력이 없습니다.',
                    style: TextStyle(
                      fontSize: 14,
                      color: palette.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final e = filtered[idx];
                    final exists = File(e.savedPath).existsSync();
                    return AdaptiveCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            exists
                                ? cupertino.CupertinoIcons.check_mark_circled_solid
                                : cupertino.CupertinoIcons.doc,
                            size: 22,
                            color: exists
                                ? palette.success
                                : palette.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.fileName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${e.postTitle} · ${UiFormatters.formatBytes(e.fileSizeBytes)} · '
                                  '${e.mirrorHost.displayName} · ${UiFormatters.formatDate(e.completedAt)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.textSecondary,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  e.savedPath,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: palette.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              exists ? '파일 있음' : '이동/삭제됨',
                              style: TextStyle(
                                fontSize: 11,
                                color: palette.textPrimary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          AdaptiveIconButton(
                            tooltip: '폴더 열기',
                            icon: cupertino.CupertinoIcons.folder_open,
                            onPressed: () =>
                                DesktopPlatform.openFolderInFileManager(
                              e.savedPath,
                            ),
                          ),
                          AdaptiveIconButton(
                            tooltip: '이력 삭제',
                            icon: cupertino.CupertinoIcons.delete,
                            onPressed: () => ref
                                .read(historyProvider.notifier)
                                .deleteEntry(e.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
