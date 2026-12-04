import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n_extensions.dart';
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
    final l10n = context.l10n;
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
                    placeholder: l10n.historySearchPlaceholder,
                    onChanged: (val) =>
                        ref.read(historyFilterProvider.notifier).setFilter(val),
                    onClear: () =>
                        ref.read(historyFilterProvider.notifier).clear(),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.historyTotalCount(filtered.length),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(width: 8),
                AdaptiveIconButton(
                  tooltip: l10n.refresh,
                  onPressed: () => ref.read(historyProvider.notifier).refresh(),
                  icon: cupertino.CupertinoIcons.refresh,
                ),
                if (entries.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  AdaptiveButton(
                    label: l10n.clearHistory,
                    icon: cupertino.CupertinoIcons.trash,
                    sfSymbol: 'trash',
                    variant: AdaptiveButtonVariant.text,
                    onPressed: () async {
                      final confirm = await showAdaptiveConfirmDialog(
                        context,
                        title: l10n.clearHistoryDialogTitle,
                        message: l10n.clearHistoryDialogMessage,
                        confirmLabel: l10n.delete,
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
                    l10n.emptyHistory,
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
                              exists
                                  ? l10n.fileExistsBadge
                                  : l10n.fileMovedOrDeletedBadge,
                              style: TextStyle(
                                fontSize: 11,
                                color: palette.textPrimary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          AdaptiveIconButton(
                            tooltip: l10n.openFolderAction,
                            icon: cupertino.CupertinoIcons.folder_open,
                            onPressed: () =>
                                DesktopPlatform.openFolderInFileManager(
                              e.savedPath,
                            ),
                          ),
                          AdaptiveIconButton(
                            tooltip: l10n.deleteHistoryTooltip,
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
