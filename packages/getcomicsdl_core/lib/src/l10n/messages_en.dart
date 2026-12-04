import 'core_messages.dart';

const CoreMessages coreMessagesEn = _CoreMessagesEn();

final class _CoreMessagesEn extends CoreMessages {
  const _CoreMessagesEn();

  @override
  String get languageCode => 'en';

  @override
  String get alreadyCompletedSkipped => 'Already downloaded (skipped)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName is not supported for automatic download (browser required)';

  @override
  String get duplicateFileExistsSkipped =>
      'Skipped because the file already exists';

  @override
  String get notificationDownloadCompleteTitle => 'Download Complete';

  @override
  String get noDownloadLinksAvailable => 'No download links available';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Unable to download from any automatic mirror due to DMCA or removal';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Only mirrors requiring login or browser verification remain';

  @override
  String get notificationBatchEndedTitle => 'Download Batch Finished';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Succeeded: $completed · Failed/DMCA: $failed · Skipped: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count completed ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '$count skipped (duplicate)';

  @override
  String notificationFailedCount(int count) => '$count failed/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Downloads Complete (With Failures)';

  @override
  String get batchPreparing => 'Preparing batch search';

  @override
  String get batchNoPagesFetched => 'Failed to fetch any search pages.';

  @override
  String get batchWaitingDownloads => 'Waiting for queued downloads to finish';

  @override
  String batchDryRunEstimate(int count) =>
      'Estimated $count files to download';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Search stopped. $enqueuedCount queued';

  @override
  String get batchCompleted => 'Batch completed';

  @override
  String get batchCompletedWithPageErrors =>
      'Some pages failed · Batch finished';

  @override
  String batchFailed(Object error) => 'Batch failed: $error';

  @override
  String get batchCancelled => 'Batch download cancelled.';

  @override
  String batchCancelFailed(Object error) => 'Failed to cancel batch: $error';

  @override
  String batchEndFailed(Object error) => 'Failed to finalize batch: $error';

  @override
  String batchCrawlingPage(int page) => 'Searching page $page';

  @override
  String batchPageFailed(int page) => 'Failed to fetch page $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Search aborted after failing to fetch page $page.';

  @override
  String batchPageNoResults(int page) => 'No search results on page $page.';

  @override
  String batchPageDone(int page) => 'Processed page $page';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active active/queued · $paused paused';

  @override
  String get batchTaskStreamClosed =>
      'Download task stream closed unexpectedly.';
}
