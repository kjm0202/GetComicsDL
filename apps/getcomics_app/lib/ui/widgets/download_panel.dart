import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../formatters.dart';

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
    final theme = Theme.of(context);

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '다운로드 큐 (${tasks.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (activeCount > 0)
                    IconButton(
                      tooltip: '모두 일시정지',
                      icon: const Icon(Icons.pause_circle_outline, size: 20),
                      onPressed: manager.pauseAll,
                    ),
                  if (pausedCount > 0)
                    IconButton(
                      tooltip: '모두 재개',
                      icon: const Icon(Icons.play_circle_outline, size: 20),
                      onPressed: manager.resumeAll,
                    ),
                  IconButton(
                    tooltip: '완료/건너뜀/취소 정리',
                    icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                    onPressed: manager.clearCompleted,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: '전체',
                      selected: _filter == _QueueFilter.all,
                      onTap: () => setState(() => _filter = _QueueFilter.all),
                    ),
                    const SizedBox(width: 6),
                    _FilterChip(
                      label: '진행 중 ($activeCount)',
                      selected: _filter == _QueueFilter.active,
                      onTap: () => setState(() => _filter = _QueueFilter.active),
                    ),
                    const SizedBox(width: 6),
                    _FilterChip(
                      label: '대기/정지',
                      selected: _filter == _QueueFilter.queued,
                      onTap: () => setState(() => _filter = _QueueFilter.queued),
                    ),
                    const SizedBox(width: 6),
                    _FilterChip(
                      label: '완료',
                      selected: _filter == _QueueFilter.completed,
                      onTap: () =>
                          setState(() => _filter = _QueueFilter.completed),
                    ),
                    const SizedBox(width: 6),
                    _FilterChip(
                      label: '실패/DMCA ($failedCount)',
                      selected: _filter == _QueueFilter.failed,
                      onTap: () => setState(() => _filter = _QueueFilter.failed),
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColor = UiFormatters.statusColor(task.status, scheme);
    final displayName = task.resolvedFileName ?? task.itemLabel;
    final progress = task.progress;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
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
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (task.status == DownloadStatus.downloading ||
                task.status == DownloadStatus.paused ||
                task.status == DownloadStatus.resolving) ...[
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${UiFormatters.formatBytes(task.downloadedBytes)} / ${UiFormatters.formatBytes(task.totalBytes)}'
                      '${progress != null ? " (${(progress * 100).toStringAsFixed(1)}%)" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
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
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w500,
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
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ] else if (task.errorSummary != null) ...[
              Text(
                task.errorSummary!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: statusColor,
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
                  TextButton.icon(
                    onPressed: onPause,
                    icon: const Icon(Icons.pause, size: 16),
                    label: const Text('일시정지'),
                  ),
                if (task.status == DownloadStatus.paused)
                  TextButton.icon(
                    onPressed: onResume,
                    icon: const Icon(Icons.play_arrow, size: 16),
                    label: const Text('재개'),
                  ),
                if (!task.status.isTerminal)
                  TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('취소'),
                  ),
                if (task.status == DownloadStatus.completed &&
                    task.targetPath != null)
                  TextButton.icon(
                    onPressed: () =>
                        DesktopPlatform.openFolderInFileManager(task.targetPath!),
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: const Text('폴더 열기'),
                  ),
                if (task.status.isFailed) ...[
                  if (task.attempts.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _showFailureDetailsDialog(context, task),
                      icon: const Icon(Icons.info_outline, size: 16),
                      label: const Text('실패 상세'),
                    ),
                  TextButton.icon(
                    onPressed: () => DesktopPlatform.openExternalUrl(task.postUrl),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('브라우저'),
                  ),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('재시도'),
                  ),
                ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFailureDetailsDialog(BuildContext context, DownloadTask task) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('미러 시도 내역 — ${task.itemLabel}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.errorSummary != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      task.errorSummary!,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                for (final a in task.attempts)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      a.reason.isPermanentDeletion
                          ? Icons.gavel
                          : Icons.warning_amber,
                      color: Theme.of(ctx).colorScheme.error,
                    ),
                    title: Text(
                      '${a.host.displayName} (${a.reason.name}'
                      '${a.httpStatus != null ? " · HTTP ${a.httpStatus}" : ""})',
                    ),
                    subtitle: Text(a.message),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => DesktopPlatform.openExternalUrl(task.postUrl),
            child: const Text('게시물 브라우저 열기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
}
