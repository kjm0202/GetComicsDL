import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../l10n/l10n_extensions.dart';
import '../../platform/desktop_platform.dart';
import '../../state/batch_provider.dart';
import '../../state/core_providers.dart';
import '../adaptive/adaptive.dart';
import '../formatters.dart';
import '../platform_style.dart';

enum _QueueFilter { all, active, queued, completed, failed }

class DownloadPanel extends ConsumerStatefulWidget {
  const DownloadPanel({super.key});

  @override
  ConsumerState<DownloadPanel> createState() => _DownloadPanelState();
}

class _DownloadPanelState extends ConsumerState<DownloadPanel> {
  _QueueFilter _filter = _QueueFilter.all;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    final manager = ref.watch(downloadManagerProvider);
    final tasks = tasksAsync.value ?? manager.tasks;
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;

    final filtered = tasks.where((t) {
      return switch (_filter) {
        _QueueFilter.all => true,
        _QueueFilter.active =>
          t.status == DownloadStatus.downloading ||
              t.status == DownloadStatus.resolving,
        _QueueFilter.queued =>
          t.status == DownloadStatus.queued || t.status == DownloadStatus.paused,
        _QueueFilter.completed =>
          t.status == DownloadStatus.completed ||
              t.status == DownloadStatus.skippedDuplicate,
        _QueueFilter.failed => t.status.isFailed,
      };
    }).toList();

    final activeCount = tasks.where((t) => t.status.isActive).length;
    final pausedCount =
        tasks.where((t) => t.status == DownloadStatus.paused).length;
    final failedCount = tasks.where((t) => t.status.isFailed).length;
    final retryableFailedCount =
        tasks.where((t) => t.status == DownloadStatus.failedRetryable).length;
    final terminalCount = tasks.where((t) => t.status.isTerminal).length;
    final nonTerminalCount = tasks.length - terminalCount;
    final totalSpeed = tasks
        .where((t) => t.status == DownloadStatus.downloading)
        .fold<double>(0.0, (sum, t) => sum + t.bytesPerSecond);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.downloadQueueTitle(tasks.length),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const Spacer(),
                  if (retryableFailedCount > 0)
                    AdaptiveIconButton(
                      tooltip: l10n.retryAllFailedTooltip(retryableFailedCount),
                      icon: cupertino.CupertinoIcons.refresh_circled,
                      onPressed: () async {
                        final count = await manager.retryAllFailed();
                        if (context.mounted && count > 0) {
                          showAdaptiveBanner(
                            context,
                            title: l10n.retryAllFailedBannerTitle,
                            message: l10n.retryAllFailedBannerMessage(count),
                            duration: const Duration(seconds: 2),
                          );
                        }
                      },
                    ),
                  if (activeCount > 0)
                    AdaptiveIconButton(
                      tooltip: l10n.pauseAllTooltip,
                      icon: cupertino.CupertinoIcons.pause_circle,
                      onPressed: manager.pauseAll,
                    ),
                  if (pausedCount > 0)
                    AdaptiveIconButton(
                      tooltip: l10n.resumeAllTooltip,
                      icon: cupertino.CupertinoIcons.play_circle,
                      onPressed: manager.resumeAll,
                    ),
                  if (nonTerminalCount > 0)
                    AdaptiveIconButton(
                      tooltip: l10n.cancelAllActiveTooltip,
                      icon: cupertino.CupertinoIcons.xmark_circle,
                      onPressed: () async {
                        final confirm = await showAdaptiveConfirmDialog(
                          context,
                          title: l10n.cancelAllDialogTitle,
                          message: l10n.cancelAllDialogMessage(nonTerminalCount),
                          confirmLabel: l10n.cancelAllConfirm,
                          destructive: true,
                        );
                        if (!confirm) return;
                        ref.read(batchProvider.notifier).cancelBatch();
                        await manager.cancelAllActive();
                      },
                    ),
                  AdaptiveIconButton(
                    tooltip: l10n.clearCompletedTooltip,
                    icon: cupertino.CupertinoIcons.trash,
                    onPressed: manager.clearCompleted,
                  ),
                ],
              ),
              if (tasks.length > 1) ...[
                const SizedBox(height: 6),
                AdaptiveProgressBar(
                  value: (terminalCount / tasks.length).clamp(0.0, 1.0),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      l10n.queueProgressSummary(terminalCount, tasks.length),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const Spacer(),
                    if (totalSpeed > 0)
                      Text(
                        UiFormatters.formatSpeed(totalSpeed),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: palette.primary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AdaptiveFilterChip(
                      label: l10n.filterAll,
                      selected: _filter == _QueueFilter.all,
                      onTap: () => setState(() => _filter = _QueueFilter.all),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: l10n.filterActive(activeCount),
                      selected: _filter == _QueueFilter.active,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.active),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: l10n.filterQueuedPaused,
                      selected: _filter == _QueueFilter.queued,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.queued),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: l10n.filterCompleted,
                      selected: _filter == _QueueFilter.completed,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.completed),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: l10n.filterFailed(failedCount),
                      selected: _filter == _QueueFilter.failed,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.failed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    l10n.emptyQueueForFilter,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: palette.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(10),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _DownloadTaskTile(
                    task: filtered[index],
                    onPause: () => manager.pauseTask(filtered[index].id),
                    onResume: () => manager.resumeTask(filtered[index].id),
                    onRetry: () => manager.retryTask(filtered[index].id),
                    onCancel: () => manager.cancelTask(filtered[index].id),
                  ),
                ),
        ),
      ],
    );
  }
}

class _DownloadTaskTile extends StatelessWidget {
  const _DownloadTaskTile({
    required this.task,
    required this.onPause,
    required this.onResume,
    required this.onRetry,
    required this.onCancel,
  });

  final DownloadTask task;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    final statusColor = UiFormatters.statusColor(task.status, palette);
    final displayName = task.resolvedFileName ?? task.itemLabel;
    final progress = task.progress;

    return AdaptiveCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  UiFormatters.statusLabel(task, l10n),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (task.status == DownloadStatus.downloading ||
              task.status == DownloadStatus.paused ||
              task.status == DownloadStatus.resolving) ...[
            AdaptiveProgressBar(value: progress),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${UiFormatters.formatBytes(task.downloadedBytes)} / ${UiFormatters.formatBytes(task.totalBytes)}'
                    '${progress != null ? " (${(progress * 100).toStringAsFixed(1)}%)" : ""}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                if (task.status == DownloadStatus.downloading) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${UiFormatters.formatSpeed(task.bytesPerSecond)}'
                      '${task.estimatedRemaining != null ? " · ${UiFormatters.formatEta(task.estimatedRemaining, l10n)}" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.primary,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else if (task.status == DownloadStatus.completed) ...[
            Text(
              '${UiFormatters.formatBytes(task.totalBytes ?? task.downloadedBytes)} · ${task.targetPath ?? ""}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: palette.textSecondary,
                decoration: TextDecoration.none,
              ),
            ),
          ] else if (task.errorSummary != null) ...[
            Text(
              task.errorSummary!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: statusColor,
                decoration: TextDecoration.none,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              runSpacing: 2,
              children: [
                if (task.status.isActive)
                  AdaptiveButton(
                    label: l10n.pauseAction,
                    icon: cupertino.CupertinoIcons.pause,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onPause,
                  ),
                if (task.status == DownloadStatus.paused)
                  AdaptiveButton(
                    label: l10n.resumeAction,
                    icon: cupertino.CupertinoIcons.play,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onResume,
                  ),
                if (!task.status.isTerminal)
                  AdaptiveButton(
                    label: l10n.cancelAction,
                    icon: cupertino.CupertinoIcons.xmark,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onCancel,
                  ),
                if (task.status == DownloadStatus.completed &&
                    task.targetPath != null)
                  AdaptiveButton(
                    label: l10n.openFolderAction,
                    icon: cupertino.CupertinoIcons.folder_open,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: () =>
                        DesktopPlatform.openFolderInFileManager(task.targetPath!),
                  ),
                if (task.status.isFailed) ...[
                  if (task.attempts.isNotEmpty)
                    AdaptiveButton(
                      label: l10n.failureDetailsAction,
                      icon: cupertino.CupertinoIcons.info_circle,
                      variant: AdaptiveButtonVariant.text,
                      useNativeControl: false,
                      onPressed: () => _showFailureDetailsDialog(context, task),
                    ),
                  AdaptiveButton(
                    label: l10n.browserAction,
                    icon: cupertino.CupertinoIcons.arrow_up_right_square,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: () => DesktopPlatform.openExternalUrl(task.postUrl),
                  ),
                  AdaptiveButton(
                    label: l10n.retryAction,
                    icon: cupertino.CupertinoIcons.refresh,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onRetry,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFailureDetailsDialog(BuildContext context, DownloadTask task) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    showAdaptiveDetailDialog(
      context,
      title: l10n.failureDetailsTitle(task.itemLabel),
      secondaryActionLabel: l10n.openPostBrowserAction,
      onSecondaryAction: () => DesktopPlatform.openExternalUrl(task.postUrl),
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.errorSummary != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  task.errorSummary!,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            for (final a in task.attempts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      a.reason.isPermanentDeletion
                          ? cupertino.CupertinoIcons.exclamationmark_shield
                          : cupertino.CupertinoIcons.exclamationmark_triangle,
                      size: 18,
                      color: palette.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${a.host.displayName} (${a.reason.name}'
                            '${a.httpStatus != null ? " · HTTP ${a.httpStatus}" : ""})',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            a.message,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: palette.textSecondary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
