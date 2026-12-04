import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../state/batch_provider.dart';
import '../../state/core_providers.dart';
import '../adaptive/adaptive.dart';
import '../formatters.dart';
import '../platform_style.dart';

/// Live progress banner displayed while a batch search/download run is active or settled.
class BatchProgressBanner extends ConsumerWidget {
  const BatchProgressBanner({super.key});

  static String _phaseLabel(BatchPhase phase, AppLocalizations l10n) =>
      switch (phase) {
        BatchPhase.idle => l10n.batchPhaseIdle,
        BatchPhase.crawling => l10n.batchPhaseCrawling,
        BatchPhase.draining => l10n.batchPhaseDraining,
        BatchPhase.completed => l10n.batchPhaseCompleted,
        BatchPhase.cancelled => l10n.batchPhaseCancelled,
        BatchPhase.failed => l10n.batchPhaseFailed,
      };

  static Color _phaseColor(BatchPhase phase, AdaptivePalette palette) =>
      switch (phase) {
        BatchPhase.completed => palette.success,
        BatchPhase.failed => palette.error,
        BatchPhase.cancelled => palette.warning,
        _ => palette.primary,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batch = ref.watch(batchProvider);
    if (batch == null) return const SizedBox.shrink();

    final manager = ref.watch(downloadManagerProvider);
    final allTasks = ref.watch(tasksProvider).value ?? manager.tasks;
    final batchIds = batch.enqueuedTaskIds.toSet();
    final tasks = [
      for (final task in allTasks)
        if (batchIds.contains(task.id)) task,
    ];

    final completed =
        tasks.where((t) => t.status == DownloadStatus.completed).length;
    final failed = tasks.where((t) => t.status.isFailed).length;
    final cancelled =
        tasks.where((t) => t.status == DownloadStatus.cancelled).length;
    final duplicate =
        tasks.where((t) => t.status == DownloadStatus.skippedDuplicate).length;
    final terminal = tasks.where((t) => t.status.isTerminal).length;
    final active = tasks.where((t) => t.status.isActive).length;
    final totalSpeed = tasks
        .where((t) => t.status == DownloadStatus.downloading)
        .fold<double>(0.0, (sum, t) => sum + t.bytesPerSecond);

    final skipped = batch.skippedCompletedFiles +
        batch.skippedUnsupportedFiles +
        batch.skippedDuplicateInBatchFiles +
        duplicate;

    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    final phaseColor = _phaseColor(batch.phase, palette);
    final notifier = ref.read(batchProvider.notifier);

    final double? fraction = batch.isCrawling
        ? batch.crawlProgress
        : batchIds.isEmpty
            ? (batch.phase == BatchPhase.completed ? 1.0 : null)
            : (terminal / batchIds.length).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: AdaptiveCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  cupertino.CupertinoIcons.square_stack_3d_down_right,
                  size: 16,
                  color: phaseColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.batchBannerTitle(batch.query),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: phaseColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _phaseLabel(batch.phase, l10n),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: phaseColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      if (totalSpeed > 0)
                        Text(
                          UiFormatters.formatSpeed(totalSpeed),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: palette.primary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (batch.pageErrors.isNotEmpty)
                      AdaptiveButton(
                        label: l10n.batchPageErrorsButton(
                          batch.pageErrors.length,
                        ),
                        variant: AdaptiveButtonVariant.text,
                        useNativeControl: false,
                        onPressed: () => _showPageErrors(context, batch),
                      ),
                    if (batch.isCrawling)
                      AdaptiveButton(
                        label: l10n.batchStopCrawling,
                        icon: cupertino.CupertinoIcons.stop_circle,
                        variant: AdaptiveButtonVariant.outlined,
                        useNativeControl: false,
                        onPressed: notifier.stopCrawling,
                      ),
                    if (batch.isRunning)
                      AdaptiveButton(
                        label: l10n.batchCancelButton,
                        icon: cupertino.CupertinoIcons.xmark_circle,
                        variant: AdaptiveButtonVariant.outlined,
                        useNativeControl: false,
                        onPressed: () async {
                          final confirm = await showAdaptiveConfirmDialog(
                            context,
                            title: l10n.batchCancelDialogTitle,
                            message: l10n.batchCancelDialogMessage,
                            confirmLabel: l10n.batchCancelConfirm,
                            destructive: true,
                          );
                          if (!confirm || !context.mounted) return;
                          final latest = ref.read(batchProvider);
                          if (latest != null &&
                              latest.isRunning &&
                              latest.startedAt == batch.startedAt &&
                              latest.query == batch.query) {
                            ref.read(batchProvider.notifier).cancelBatch();
                          }
                        },
                      ),
                    if (!batch.isRunning)
                      AdaptiveButton(
                        label: l10n.close,
                        variant: AdaptiveButtonVariant.text,
                        useNativeControl: false,
                        onPressed: notifier.dismiss,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            AdaptiveProgressBar(value: fraction),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  l10n.batchCrawlSummary(
                    batch.pagesFetched,
                    '${batch.totalPages ?? '?'}',
                    batch.discoveredPosts,
                    batch.discoveredFiles,
                    batch.enqueuedFiles,
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  '${l10n.batchDownloadSummary(completed, active, skipped, failed)}'
                  '${cancelled > 0 ? l10n.batchCancelledCountSuffix(cancelled) : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
            if (batch.statusMessage != null && batch.statusMessage!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  batch.statusMessage!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: batch.crawlStoppedEarly
                        ? palette.warning
                        : palette.textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showPageErrors(BuildContext context, BatchDownloadProgress batch) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    showAdaptiveDetailDialog(
      context,
      title: l10n.batchPageErrorsDialogTitle(batch.pageErrors.length),
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final err in batch.pageErrors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  '${l10n.batchPageErrorLine(err.page)}'
                  '${err.statusCode != null ? ' (HTTP ${err.statusCode})' : ''}: '
                  '${err.message}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: palette.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
