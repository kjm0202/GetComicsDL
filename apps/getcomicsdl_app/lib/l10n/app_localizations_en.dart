// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navSearchQueue => 'Search & Queue';

  @override
  String get navSearchQueueShort => 'Search/Queue';

  @override
  String get navHistory => 'Download History';

  @override
  String get navHistoryShort => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get sidebarLibrary => 'Library';

  @override
  String get macosNativeUi => 'macOS Native UI';

  @override
  String get searchComicsPlaceholder => 'Search comics';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Title or keyword';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get searchButton => 'Search';

  @override
  String get initializingMessage =>
      'Initializing storage and download queue...';

  @override
  String initializationError(String error) {
    return 'Initialization error: $error';
  }

  @override
  String get openFolderAction => 'Open Folder';

  @override
  String get confirm => 'Confirm';

  @override
  String get softwareUpdates => 'Software updates';

  @override
  String get autoCheckUpdates => 'Automatically check for updates';

  @override
  String get autoDownloadUpdates => 'Automatically download updates';

  @override
  String get checkUpdatesNow => 'Check for updates now';

  @override
  String get upToDate => 'You’re up to date.';

  @override
  String get updatesUnavailable =>
      'In-app updates are available in release packages.';

  @override
  String get updateSettingsError =>
      'Couldn’t access the updater. Please try again.';

  @override
  String get installAndRestart => 'Install and restart';

  @override
  String get appUpdateFailed =>
      'Update failed. Check that you can write to the AppImage folder and try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get refresh => 'Refresh';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsAppLanguageTitle => 'App Language';

  @override
  String get settingsAppLanguageSubtitle =>
      'Follows the OS language on first launch (falls back to English)';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => 'UI Style (Platform Native Theme)';

  @override
  String get settingsDesktopToolkitTitle => 'Desktop UI Toolkit';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Switch between macOS (Cupertino Native), Windows (Fluent UI), and Linux (Yaru) styles live';

  @override
  String get settingsStorageSection => 'Storage Path & File Organization';

  @override
  String get settingsDefaultFolder => 'Default Download Folder';

  @override
  String get settingsChooseFolder => 'Choose Folder';

  @override
  String get settingsSelectThisFolder => 'Select This Folder';

  @override
  String get settingsFolderOrganizeRule => 'Folder Organization Rule';

  @override
  String get settingsDuplicatePolicy => 'Duplicate File Policy';

  @override
  String get organizeFlat => 'Single Folder';

  @override
  String get organizeByQuery => 'By Search Query';

  @override
  String get organizeByPost => 'By Post';

  @override
  String get organizeByQueryAndPost => 'By Query / Post';

  @override
  String get duplicateSkip => 'Skip';

  @override
  String get duplicateOverwrite => 'Overwrite';

  @override
  String get duplicateRename => 'Rename with Number';

  @override
  String get settingsMultiConnSection =>
      'High-Speed Multi-Connection Downloads';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Concurrent file downloads: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Connections (threads) per file: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Downloads in parallel segments when the server supports Range 206 (auto-falls back to single connection on HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Minimum file size for segmented download: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Automatically resume interrupted downloads on startup';

  @override
  String get settingsNotificationSection => 'Download Completion Notifications';

  @override
  String get settingsNotificationMode => 'Notification Mode';

  @override
  String get notificationBatchSummary => 'Summary when queue finishes';

  @override
  String get notificationPerFile => 'Per completed file';

  @override
  String get notificationOff => 'Off';

  @override
  String get settingsNotifyOnFailure =>
      'Include failed/DMCA items in notifications';

  @override
  String get settingsNotifyOnlyBackground =>
      'OS notification only in background (in-app banner when focused)';

  @override
  String get settingsNotificationSound => 'Play notification sound';

  @override
  String get settingsSendTestNotification => 'Send Test Notification';

  @override
  String get testNotificationTitle => 'GetComicsDL Test Notification';

  @override
  String get testNotificationBody =>
      'Download completion OS notifications are working properly.';

  @override
  String get settingsMirrorPrioritySection =>
      'Mirror Priority (Drag to Reorder)';

  @override
  String get searchFieldPlaceholder =>
      'Search keywords (e.g., Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Search keywords (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Organize: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Organize';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Organize: $mode';
  }

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectAllTooltip => 'Select all loaded items';

  @override
  String get deselectAllTooltip => 'Clear all selections';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded of $total results';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return 'Download Selected ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Download Selected';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return 'Download selected ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Batch Download';

  @override
  String get batchRunning => 'Batch Running';

  @override
  String get batchDownloadTooltip =>
      'Automatically batch-download all pages for the current search query';

  @override
  String get enqueuedBannerTitle => 'Added to Download Queue';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return 'Added $count $_temp0 to the download queue.';
  }

  @override
  String get batchErrorBannerTitle => 'Batch Download Error';

  @override
  String get emptySearchHintToolbar =>
      'Enter keywords in the toolbar search bar (⌘F) to find comics.';

  @override
  String get emptySearchHintDefault =>
      'Enter keywords in the search bar above to find comics.';

  @override
  String noSearchResults(String query) {
    return 'No search results found for \"$query\".';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Load More (Page $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'An error occurred while searching: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Failed to load more pages: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return '$count $_temp0 selected · $organizeMode';
  }

  @override
  String get searchingStatus => 'Searching...';

  @override
  String get openPostInBrowserTooltip => 'Open post in browser';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'files',
      one: 'file',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Downloaded';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Partial ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'No auto mirrors (browser/login required)';

  @override
  String get collapseFilesTooltip => 'Collapse file list';

  @override
  String get expandFilesTooltip => 'Expand to select individual files';

  @override
  String get itemCompletedBadge => 'Completed';

  @override
  String downloadQueueTitle(int count) {
    return 'Download Queue ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Retry all failed items ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Retrying Failed Items';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return 'Re-queued $count $_temp0.';
  }

  @override
  String get pauseAllTooltip => 'Pause all';

  @override
  String get resumeAllTooltip => 'Resume all';

  @override
  String get cancelAllActiveTooltip => 'Cancel all active/queued items';

  @override
  String get cancelAllDialogTitle => 'Cancel Entire Download Queue';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return 'Cancel all $count active or queued $_temp0?';
  }

  @override
  String get cancelAllConfirm => 'Cancel All';

  @override
  String get clearCompletedTooltip => 'Clear completed/skipped/cancelled';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Processed $done / $total';
  }

  @override
  String get filterAll => 'All';

  @override
  String filterActive(int count) {
    return 'Active ($count)';
  }

  @override
  String get filterQueuedPaused => 'Queued/Paused';

  @override
  String get filterCompleted => 'Completed';

  @override
  String filterFailed(int count) {
    return 'Failed/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'No downloads in this status.';

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Resume';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get failureDetailsAction => 'Failure Details';

  @override
  String get browserAction => 'Browser';

  @override
  String get retryAction => 'Retry';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Mirror Attempts — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Open Post in Browser';

  @override
  String etaSeconds(int seconds) {
    return '${seconds}s left';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s left';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m left';
  }

  @override
  String get statusQueued => 'Queued';

  @override
  String statusResolving(String host) {
    return 'Resolving ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Downloading';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads threads';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Single';
  }

  @override
  String statusCompleted(String host) {
    return 'Completed ($host)';
  }

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusSkippedDuplicate => 'Skipped (Duplicate)';

  @override
  String get statusFailedDmca => 'DMCA / Removed';

  @override
  String get statusFailedBrowserRequired => 'Browser Auth Required';

  @override
  String get statusFailedRetryable => 'Failed (Retryable)';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get historySearchPlaceholder => 'Search download history...';

  @override
  String historyTotalCount(int count) {
    return 'Total $count';
  }

  @override
  String get clearHistory => 'Clear History';

  @override
  String get clearHistoryTooltip => 'Clear all history';

  @override
  String get clearHistoryDialogTitle => 'Clear All History';

  @override
  String get clearHistoryDialogMessage =>
      'Clear all completed download history entries? (Downloaded files on disk will not be deleted)';

  @override
  String get emptyHistory => 'No completed download history yet.';

  @override
  String get fileExistsBadge => 'File Exists';

  @override
  String get fileMovedOrDeletedBadge => 'Moved/Deleted';

  @override
  String get deleteHistoryTooltip => 'Delete Entry';

  @override
  String get batchDialogTitle => 'Batch Download';

  @override
  String batchDialogQuery(String query) {
    return 'Query: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return 'Estimated results: ~$items items · $pages pages';
  }

  @override
  String get batchStartPage => 'Start Page';

  @override
  String get batchMaxPages => 'Max Pages';

  @override
  String get batchMaxPagesHint => 'All';

  @override
  String get batchMaxPosts => 'Max Posts';

  @override
  String get batchMaxPostsHint => 'Unlimited';

  @override
  String get batchPerPage => 'Per Page (1–100)';

  @override
  String get batchPageDelayMs => 'Page Request Delay (ms)';

  @override
  String get batchOrganizeMode => 'Folder Organization';

  @override
  String get batchSkipCompleted => 'Skip already completed items';

  @override
  String get batchSkipUnsupported => 'Skip items with only unsupported mirrors';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Save to: $dir · Duplicate policy: $policy';
  }

  @override
  String get batchStartButton => 'Start Batch Download';

  @override
  String get batchEmptyQueryError => 'Search query is empty.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: enter an integer ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: enter an integer between $min and $max.';
  }

  @override
  String get batchPhaseIdle => 'Idle';

  @override
  String get batchPhaseCrawling => 'Collecting search results';

  @override
  String get batchPhaseDraining => 'Batch downloading';

  @override
  String get batchPhaseCompleted => 'Batch Complete';

  @override
  String get batchPhaseCancelled => 'Batch Cancelled';

  @override
  String get batchPhaseFailed => 'Batch Error';

  @override
  String batchBannerTitle(String query) {
    return 'Batch: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Page Errors ($count)';
  }

  @override
  String get batchStopCrawling => 'Stop Crawling';

  @override
  String get batchCancelButton => 'Cancel Batch';

  @override
  String get batchCancelDialogTitle => 'Cancel Batch Download';

  @override
  String get batchCancelDialogMessage =>
      'Stop collecting search results and cancel all remaining downloads in this batch?';

  @override
  String get batchCancelConfirm => 'Cancel Batch';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return 'Pages $fetched/$total · Found $posts posts / $files files · Queued $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Done $completed · Active/Queued $active · Skipped $skipped · Failed $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Cancelled $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Batch Page Fetch Errors ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Page $page';
  }
}
