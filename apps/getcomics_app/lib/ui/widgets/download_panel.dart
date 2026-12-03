import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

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
                    '다운로드 큐 (${tasks.length})',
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
                      tooltip: '실패 항목 모두 재시도 ($retryableFailedCount건)',
                      icon: cupertino.CupertinoIcons.refresh_circled,
                      onPressed: () async {
                        final count = await manager.retryAllFailed();
                        if (context.mounted && count > 0) {
                          showAdaptiveBanner(
                            context,
                            title: '실패 항목 재시도',
                            message: '$count개 항목을 다시 큐에 등록했습니다.',
                            duration: const Duration(seconds: 2),
                          );
                        }
                      },
                    ),
                  if (activeCount > 0)
                    AdaptiveIconButton(
                      tooltip: '모두 일시정지',
                      icon: cupertino.CupertinoIcons.pause_circle,
                      onPressed: manager.pauseAll,
                    ),
                  if (pausedCount > 0)
                    AdaptiveIconButton(
                      tooltip: '모두 재개',
                      icon: cupertino.CupertinoIcons.play_circle,
                      onPressed: manager.resumeAll,
                    ),
                  if (nonTerminalCount > 0)
                    AdaptiveIconButton(
                      tooltip: '진행/대기 항목 모두 취소',
                      icon: cupertino.CupertinoIcons.xmark_circle,
                      onPressed: () async {
                        final confirm = await showAdaptiveConfirmDialog(
                          context,
                          title: '다운로드 큐 전체 취소',
                          message:
                              '진행 중이거나 대기 중인 $nonTerminalCount개 항목을 모두 취소할까요?',
                          confirmLabel: '모두 취소',
                          destructive: true,
                        );
                        if (!confirm) return;
                        ref.read(batchProvider.notifier).cancelBatch();
                        await manager.cancelAllActive();
                      },
                    ),
                  AdaptiveIconButton(
                    tooltip: '완료/건너뜀/취소 정리',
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
                      '처리 완료 $terminalCount / ${tasks.length}건',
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
                      label: '전체',
                      selected: _filter == _QueueFilter.all,
                      onTap: () => setState(() => _filter = _QueueFilter.all),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: '진행 중 ($activeCount)',
                      selected: _filter == _QueueFilter.active,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.active),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: '대기/정지',
                      selected: _filter == _QueueFilter.queued,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.queued),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: '완료',
                      selected: _filter == _QueueFilter.completed,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.completed),
                    ),
                    const SizedBox(width: 6),
                    AdaptiveFilterChip(
                      label: '실패/DMCA ($failedCount)',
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
                    '해당 상태의 다운로드가 없습니다.',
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
                  UiFormatters.statusLabel(task),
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
                      '${task.estimatedRemaining != null ? " · ${UiFormatters.formatEta(task.estimatedRemaining)}" : ""}',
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
                    label: '일시정지',
                    icon: cupertino.CupertinoIcons.pause,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onPause,
                  ),
                if (task.status == DownloadStatus.paused)
                  AdaptiveButton(
                    label: '재개',
                    icon: cupertino.CupertinoIcons.play,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onResume,
                  ),
                if (!task.status.isTerminal)
                  AdaptiveButton(
                    label: '취소',
                    icon: cupertino.CupertinoIcons.xmark,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: onCancel,
                  ),
                if (task.status == DownloadStatus.completed &&
                    task.targetPath != null)
                  AdaptiveButton(
                    label: '폴더 열기',
                    icon: cupertino.CupertinoIcons.folder_open,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: () =>
                        DesktopPlatform.openFolderInFileManager(task.targetPath!),
                  ),
                if (task.status.isFailed) ...[
                  if (task.attempts.isNotEmpty)
                    AdaptiveButton(
                      label: '실패 상세',
                      icon: cupertino.CupertinoIcons.info_circle,
                      variant: AdaptiveButtonVariant.text,
                      useNativeControl: false,
                      onPressed: () => _showFailureDetailsDialog(context, task),
                    ),
                  AdaptiveButton(
                    label: '브라우저',
                    icon: cupertino.CupertinoIcons.arrow_up_right_square,
                    variant: AdaptiveButtonVariant.text,
                    useNativeControl: false,
                    onPressed: () => DesktopPlatform.openExternalUrl(task.postUrl),
                  ),
                  AdaptiveButton(
                    label: '재시도',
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
    showAdaptiveDetailDialog(
      context,
      title: '미러 시도 내역 — ${task.itemLabel}',
      secondaryActionLabel: '게시물 브라우저 열기',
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
