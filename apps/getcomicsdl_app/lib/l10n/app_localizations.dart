// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @navSearchQueue.
  ///
  /// In en, this message translates to:
  /// **'Search & Queue'**
  String get navSearchQueue;

  /// No description provided for @navSearchQueueShort.
  ///
  /// In en, this message translates to:
  /// **'Search/Queue'**
  String get navSearchQueueShort;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'Download History'**
  String get navHistory;

  /// No description provided for @navHistoryShort.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistoryShort;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @sidebarLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get sidebarLibrary;

  /// No description provided for @macosNativeUi.
  ///
  /// In en, this message translates to:
  /// **'macOS Native UI'**
  String get macosNativeUi;

  /// No description provided for @searchComicsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search comics'**
  String get searchComicsPlaceholder;

  /// No description provided for @searchTitleOrKeywordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Title or keyword'**
  String get searchTitleOrKeywordPlaceholder;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchTooltip;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @initializingMessage.
  ///
  /// In en, this message translates to:
  /// **'Initializing storage and download queue...'**
  String get initializingMessage;

  /// No description provided for @initializationError.
  ///
  /// In en, this message translates to:
  /// **'Initialization error: {error}'**
  String initializationError(String error);

  /// No description provided for @openFolderAction.
  ///
  /// In en, this message translates to:
  /// **'Open Folder'**
  String get openFolderAction;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @softwareUpdates.
  ///
  /// In en, this message translates to:
  /// **'Software updates'**
  String get softwareUpdates;

  /// No description provided for @autoCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Automatically check for updates'**
  String get autoCheckUpdates;

  /// No description provided for @autoDownloadUpdates.
  ///
  /// In en, this message translates to:
  /// **'Automatically download updates'**
  String get autoDownloadUpdates;

  /// No description provided for @checkUpdatesNow.
  ///
  /// In en, this message translates to:
  /// **'Check for updates now'**
  String get checkUpdatesNow;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You’re up to date.'**
  String get upToDate;

  /// No description provided for @updatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'In-app updates are available in release packages.'**
  String get updatesUnavailable;

  /// No description provided for @updateSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t access the updater. Please try again.'**
  String get updateSettingsError;

  /// No description provided for @installAndRestart.
  ///
  /// In en, this message translates to:
  /// **'Install and restart'**
  String get installAndRestart;

  /// No description provided for @appUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed. Check that you can write to the AppImage folder and try again.'**
  String get appUpdateFailed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAppLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguageTitle;

  /// No description provided for @settingsAppLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follows the OS language on first launch (falls back to English)'**
  String get settingsAppLanguageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @settingsUiStyleSection.
  ///
  /// In en, this message translates to:
  /// **'UI Style (Platform Native Theme)'**
  String get settingsUiStyleSection;

  /// No description provided for @settingsDesktopToolkitTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop UI Toolkit'**
  String get settingsDesktopToolkitTitle;

  /// No description provided for @settingsDesktopToolkitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between macOS (Cupertino Native), Windows (Fluent UI), and Linux (Yaru) styles live'**
  String get settingsDesktopToolkitSubtitle;

  /// No description provided for @settingsStorageSection.
  ///
  /// In en, this message translates to:
  /// **'Storage Path & File Organization'**
  String get settingsStorageSection;

  /// No description provided for @settingsDefaultFolder.
  ///
  /// In en, this message translates to:
  /// **'Default Download Folder'**
  String get settingsDefaultFolder;

  /// No description provided for @settingsChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose Folder'**
  String get settingsChooseFolder;

  /// No description provided for @settingsSelectThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Select This Folder'**
  String get settingsSelectThisFolder;

  /// No description provided for @settingsFolderOrganizeRule.
  ///
  /// In en, this message translates to:
  /// **'Folder Organization Rule'**
  String get settingsFolderOrganizeRule;

  /// No description provided for @settingsDuplicatePolicy.
  ///
  /// In en, this message translates to:
  /// **'Duplicate File Policy'**
  String get settingsDuplicatePolicy;

  /// No description provided for @organizeFlat.
  ///
  /// In en, this message translates to:
  /// **'Single Folder'**
  String get organizeFlat;

  /// No description provided for @organizeByQuery.
  ///
  /// In en, this message translates to:
  /// **'By Search Query'**
  String get organizeByQuery;

  /// No description provided for @organizeByPost.
  ///
  /// In en, this message translates to:
  /// **'By Post'**
  String get organizeByPost;

  /// No description provided for @organizeByQueryAndPost.
  ///
  /// In en, this message translates to:
  /// **'By Query / Post'**
  String get organizeByQueryAndPost;

  /// No description provided for @duplicateSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get duplicateSkip;

  /// No description provided for @duplicateOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get duplicateOverwrite;

  /// No description provided for @duplicateRename.
  ///
  /// In en, this message translates to:
  /// **'Rename with Number'**
  String get duplicateRename;

  /// No description provided for @settingsMultiConnSection.
  ///
  /// In en, this message translates to:
  /// **'High-Speed Multi-Connection Downloads'**
  String get settingsMultiConnSection;

  /// No description provided for @settingsMaxConcurrentFiles.
  ///
  /// In en, this message translates to:
  /// **'Concurrent file downloads: {count}'**
  String settingsMaxConcurrentFiles(int count);

  /// No description provided for @settingsSegmentsPerFile.
  ///
  /// In en, this message translates to:
  /// **'Connections (threads) per file: {count}'**
  String settingsSegmentsPerFile(int count);

  /// No description provided for @settingsSegmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads in parallel segments when the server supports Range 206 (auto-falls back to single connection on HTTP 429)'**
  String get settingsSegmentsSubtitle;

  /// No description provided for @settingsMinSegmentedMb.
  ///
  /// In en, this message translates to:
  /// **'Minimum file size for segmented download: {mb} MB'**
  String settingsMinSegmentedMb(int mb);

  /// No description provided for @settingsAutoResumeOnStartup.
  ///
  /// In en, this message translates to:
  /// **'Automatically resume interrupted downloads on startup'**
  String get settingsAutoResumeOnStartup;

  /// No description provided for @settingsNotificationSection.
  ///
  /// In en, this message translates to:
  /// **'Download Completion Notifications'**
  String get settingsNotificationSection;

  /// No description provided for @settingsNotificationMode.
  ///
  /// In en, this message translates to:
  /// **'Notification Mode'**
  String get settingsNotificationMode;

  /// No description provided for @notificationBatchSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary when queue finishes'**
  String get notificationBatchSummary;

  /// No description provided for @notificationPerFile.
  ///
  /// In en, this message translates to:
  /// **'Per completed file'**
  String get notificationPerFile;

  /// No description provided for @notificationOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationOff;

  /// No description provided for @settingsNotifyOnFailure.
  ///
  /// In en, this message translates to:
  /// **'Include failed/DMCA items in notifications'**
  String get settingsNotifyOnFailure;

  /// No description provided for @settingsNotifyOnlyBackground.
  ///
  /// In en, this message translates to:
  /// **'OS notification only in background (in-app banner when focused)'**
  String get settingsNotifyOnlyBackground;

  /// No description provided for @settingsNotificationSound.
  ///
  /// In en, this message translates to:
  /// **'Play notification sound'**
  String get settingsNotificationSound;

  /// No description provided for @settingsSendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get settingsSendTestNotification;

  /// No description provided for @testNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'GetComicsDL Test Notification'**
  String get testNotificationTitle;

  /// No description provided for @testNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Download completion OS notifications are working properly.'**
  String get testNotificationBody;

  /// No description provided for @settingsMirrorPrioritySection.
  ///
  /// In en, this message translates to:
  /// **'Mirror Priority (Drag to Reorder)'**
  String get settingsMirrorPrioritySection;

  /// No description provided for @searchFieldPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search keywords (e.g., Batman, Spider-Man, Saga)'**
  String get searchFieldPlaceholder;

  /// No description provided for @searchToolbarPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search keywords (Batman, Saga...)'**
  String get searchToolbarPlaceholder;

  /// No description provided for @organizeDropdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Organize: {mode}'**
  String organizeDropdownLabel(String mode);

  /// No description provided for @organizeToolbarLabel.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organizeToolbarLabel;

  /// No description provided for @organizeToolbarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Organize: {mode}'**
  String organizeToolbarTooltip(String mode);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get deselectAll;

  /// No description provided for @selectAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select all loaded items'**
  String get selectAllTooltip;

  /// No description provided for @deselectAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear all selections'**
  String get deselectAllTooltip;

  /// No description provided for @resultsCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{loaded} of {total} results'**
  String resultsCountSummary(int total, int loaded);

  /// No description provided for @downloadSelectedWithCount.
  ///
  /// In en, this message translates to:
  /// **'Download Selected ({count} {count, plural, =1{file} other{files}})'**
  String downloadSelectedWithCount(int count);

  /// No description provided for @downloadSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Download Selected'**
  String get downloadSelectedLabel;

  /// No description provided for @downloadSelectedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download selected ({count} {count, plural, =1{file} other{files}})'**
  String downloadSelectedTooltip(int count);

  /// No description provided for @batchDownload.
  ///
  /// In en, this message translates to:
  /// **'Batch Download'**
  String get batchDownload;

  /// No description provided for @batchRunning.
  ///
  /// In en, this message translates to:
  /// **'Batch Running'**
  String get batchRunning;

  /// No description provided for @batchDownloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Automatically batch-download all pages for the current search query'**
  String get batchDownloadTooltip;

  /// No description provided for @enqueuedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Added to Download Queue'**
  String get enqueuedBannerTitle;

  /// No description provided for @enqueuedBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Added {count} {count, plural, =1{file} other{files}} to the download queue.'**
  String enqueuedBannerMessage(int count);

  /// No description provided for @batchErrorBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Download Error'**
  String get batchErrorBannerTitle;

  /// No description provided for @emptySearchHintToolbar.
  ///
  /// In en, this message translates to:
  /// **'Enter keywords in the toolbar search bar (⌘F) to find comics.'**
  String get emptySearchHintToolbar;

  /// No description provided for @emptySearchHintDefault.
  ///
  /// In en, this message translates to:
  /// **'Enter keywords in the search bar above to find comics.'**
  String get emptySearchHintDefault;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No search results found for \"{query}\".'**
  String noSearchResults(String query);

  /// No description provided for @loadMorePages.
  ///
  /// In en, this message translates to:
  /// **'Load More (Page {page}/{totalPages})'**
  String loadMorePages(int page, int totalPages);

  /// No description provided for @searchErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while searching: {error}'**
  String searchErrorMessage(String error);

  /// No description provided for @loadMoreErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load more pages: {error}'**
  String loadMoreErrorMessage(String error);

  /// No description provided for @selectedFilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{file} other{files}} selected · {organizeMode}'**
  String selectedFilesSubtitle(int count, String organizeMode);

  /// No description provided for @searchingStatus.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searchingStatus;

  /// No description provided for @openPostInBrowserTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open post in browser'**
  String get openPostInBrowserTooltip;

  /// No description provided for @fileCountChip.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{file} other{files}}'**
  String fileCountChip(int count);

  /// No description provided for @downloadCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadCompletedBadge;

  /// No description provided for @partialCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Partial ({completed}/{total})'**
  String partialCompletedBadge(int completed, int total);

  /// No description provided for @noSupportedMirrorsBadge.
  ///
  /// In en, this message translates to:
  /// **'No auto mirrors (browser/login required)'**
  String get noSupportedMirrorsBadge;

  /// No description provided for @collapseFilesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Collapse file list'**
  String get collapseFilesTooltip;

  /// No description provided for @expandFilesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Expand to select individual files'**
  String get expandFilesTooltip;

  /// No description provided for @itemCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get itemCompletedBadge;

  /// No description provided for @downloadQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Queue ({count})'**
  String downloadQueueTitle(int count);

  /// No description provided for @retryAllFailedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Retry all failed items ({count})'**
  String retryAllFailedTooltip(int count);

  /// No description provided for @retryAllFailedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Retrying Failed Items'**
  String get retryAllFailedBannerTitle;

  /// No description provided for @retryAllFailedBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Re-queued {count} {count, plural, =1{item} other{items}}.'**
  String retryAllFailedBannerMessage(int count);

  /// No description provided for @pauseAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get pauseAllTooltip;

  /// No description provided for @resumeAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get resumeAllTooltip;

  /// No description provided for @cancelAllActiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel all active/queued items'**
  String get cancelAllActiveTooltip;

  /// No description provided for @cancelAllDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Entire Download Queue'**
  String get cancelAllDialogTitle;

  /// No description provided for @cancelAllDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancel all {count} active or queued {count, plural, =1{item} other{items}}?'**
  String cancelAllDialogMessage(int count);

  /// No description provided for @cancelAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel All'**
  String get cancelAllConfirm;

  /// No description provided for @clearCompletedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear completed/skipped/cancelled'**
  String get clearCompletedTooltip;

  /// No description provided for @queueProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'Processed {done} / {total}'**
  String queueProgressSummary(int done, int total);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String filterActive(int count);

  /// No description provided for @filterQueuedPaused.
  ///
  /// In en, this message translates to:
  /// **'Queued/Paused'**
  String get filterQueuedPaused;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @filterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed/DMCA ({count})'**
  String filterFailed(int count);

  /// No description provided for @emptyQueueForFilter.
  ///
  /// In en, this message translates to:
  /// **'No downloads in this status.'**
  String get emptyQueueForFilter;

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @failureDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'Failure Details'**
  String get failureDetailsAction;

  /// No description provided for @browserAction.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get browserAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @failureDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mirror Attempts — {itemLabel}'**
  String failureDetailsTitle(String itemLabel);

  /// No description provided for @openPostBrowserAction.
  ///
  /// In en, this message translates to:
  /// **'Open Post in Browser'**
  String get openPostBrowserAction;

  /// No description provided for @etaSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s left'**
  String etaSeconds(int seconds);

  /// No description provided for @etaMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s left'**
  String etaMinutesSeconds(int minutes, int seconds);

  /// No description provided for @etaHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m left'**
  String etaHoursMinutes(int hours, int minutes);

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusResolving.
  ///
  /// In en, this message translates to:
  /// **'Resolving ({host})'**
  String statusResolving(String host);

  /// No description provided for @statusDownloadingFallback.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get statusDownloadingFallback;

  /// No description provided for @statusDownloadingSegmented.
  ///
  /// In en, this message translates to:
  /// **'{host} · {threads} threads'**
  String statusDownloadingSegmented(String host, int threads);

  /// No description provided for @statusDownloadingSingle.
  ///
  /// In en, this message translates to:
  /// **'{host} · Single'**
  String statusDownloadingSingle(String host);

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed ({host})'**
  String statusCompleted(String host);

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusSkippedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Skipped (Duplicate)'**
  String get statusSkippedDuplicate;

  /// No description provided for @statusFailedDmca.
  ///
  /// In en, this message translates to:
  /// **'DMCA / Removed'**
  String get statusFailedDmca;

  /// No description provided for @statusFailedBrowserRequired.
  ///
  /// In en, this message translates to:
  /// **'Browser Auth Required'**
  String get statusFailedBrowserRequired;

  /// No description provided for @statusFailedRetryable.
  ///
  /// In en, this message translates to:
  /// **'Failed (Retryable)'**
  String get statusFailedRetryable;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @historySearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search download history...'**
  String get historySearchPlaceholder;

  /// No description provided for @historyTotalCount.
  ///
  /// In en, this message translates to:
  /// **'Total {count}'**
  String historyTotalCount(int count);

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @clearHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear all history'**
  String get clearHistoryTooltip;

  /// No description provided for @clearHistoryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All History'**
  String get clearHistoryDialogTitle;

  /// No description provided for @clearHistoryDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear all completed download history entries? (Downloaded files on disk will not be deleted)'**
  String get clearHistoryDialogMessage;

  /// No description provided for @emptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No completed download history yet.'**
  String get emptyHistory;

  /// No description provided for @fileExistsBadge.
  ///
  /// In en, this message translates to:
  /// **'File Exists'**
  String get fileExistsBadge;

  /// No description provided for @fileMovedOrDeletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Moved/Deleted'**
  String get fileMovedOrDeletedBadge;

  /// No description provided for @deleteHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry'**
  String get deleteHistoryTooltip;

  /// No description provided for @batchDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Download'**
  String get batchDialogTitle;

  /// No description provided for @batchDialogQuery.
  ///
  /// In en, this message translates to:
  /// **'Query: \"{query}\"'**
  String batchDialogQuery(String query);

  /// No description provided for @batchDialogEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated results: ~{items} items · {pages} pages'**
  String batchDialogEstimate(int items, int pages);

  /// No description provided for @batchStartPage.
  ///
  /// In en, this message translates to:
  /// **'Start Page'**
  String get batchStartPage;

  /// No description provided for @batchMaxPages.
  ///
  /// In en, this message translates to:
  /// **'Max Pages'**
  String get batchMaxPages;

  /// No description provided for @batchMaxPagesHint.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get batchMaxPagesHint;

  /// No description provided for @batchMaxPosts.
  ///
  /// In en, this message translates to:
  /// **'Max Posts'**
  String get batchMaxPosts;

  /// No description provided for @batchMaxPostsHint.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get batchMaxPostsHint;

  /// No description provided for @batchPerPage.
  ///
  /// In en, this message translates to:
  /// **'Per Page (1–100)'**
  String get batchPerPage;

  /// No description provided for @batchPageDelayMs.
  ///
  /// In en, this message translates to:
  /// **'Page Request Delay (ms)'**
  String get batchPageDelayMs;

  /// No description provided for @batchOrganizeMode.
  ///
  /// In en, this message translates to:
  /// **'Folder Organization'**
  String get batchOrganizeMode;

  /// No description provided for @batchSkipCompleted.
  ///
  /// In en, this message translates to:
  /// **'Skip already completed items'**
  String get batchSkipCompleted;

  /// No description provided for @batchSkipUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Skip items with only unsupported mirrors'**
  String get batchSkipUnsupported;

  /// No description provided for @batchSaveLocationSummary.
  ///
  /// In en, this message translates to:
  /// **'Save to: {dir} · Duplicate policy: {policy}'**
  String batchSaveLocationSummary(String dir, String policy);

  /// No description provided for @batchStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Batch Download'**
  String get batchStartButton;

  /// No description provided for @batchEmptyQueryError.
  ///
  /// In en, this message translates to:
  /// **'Search query is empty.'**
  String get batchEmptyQueryError;

  /// No description provided for @batchRangeMinError.
  ///
  /// In en, this message translates to:
  /// **'{label}: enter an integer ≥ {min}.'**
  String batchRangeMinError(String label, int min);

  /// No description provided for @batchRangeMinMaxError.
  ///
  /// In en, this message translates to:
  /// **'{label}: enter an integer between {min} and {max}.'**
  String batchRangeMinMaxError(String label, int min, int max);

  /// No description provided for @batchPhaseIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get batchPhaseIdle;

  /// No description provided for @batchPhaseCrawling.
  ///
  /// In en, this message translates to:
  /// **'Collecting search results'**
  String get batchPhaseCrawling;

  /// No description provided for @batchPhaseDraining.
  ///
  /// In en, this message translates to:
  /// **'Batch downloading'**
  String get batchPhaseDraining;

  /// No description provided for @batchPhaseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Batch Complete'**
  String get batchPhaseCompleted;

  /// No description provided for @batchPhaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Batch Cancelled'**
  String get batchPhaseCancelled;

  /// No description provided for @batchPhaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Batch Error'**
  String get batchPhaseFailed;

  /// No description provided for @batchBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch: \"{query}\"'**
  String batchBannerTitle(String query);

  /// No description provided for @batchPageErrorsButton.
  ///
  /// In en, this message translates to:
  /// **'Page Errors ({count})'**
  String batchPageErrorsButton(int count);

  /// No description provided for @batchStopCrawling.
  ///
  /// In en, this message translates to:
  /// **'Stop Crawling'**
  String get batchStopCrawling;

  /// No description provided for @batchCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Batch'**
  String get batchCancelButton;

  /// No description provided for @batchCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Batch Download'**
  String get batchCancelDialogTitle;

  /// No description provided for @batchCancelDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Stop collecting search results and cancel all remaining downloads in this batch?'**
  String get batchCancelDialogMessage;

  /// No description provided for @batchCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel Batch'**
  String get batchCancelConfirm;

  /// No description provided for @batchCrawlSummary.
  ///
  /// In en, this message translates to:
  /// **'Pages {fetched}/{total} · Found {posts} posts / {files} files · Queued {enqueued}'**
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  );

  /// No description provided for @batchDownloadSummary.
  ///
  /// In en, this message translates to:
  /// **'Done {completed} · Active/Queued {active} · Skipped {skipped} · Failed {failed}'**
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  );

  /// No description provided for @batchCancelledCountSuffix.
  ///
  /// In en, this message translates to:
  /// **' · Cancelled {cancelled}'**
  String batchCancelledCountSuffix(int cancelled);

  /// No description provided for @batchPageErrorsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Page Fetch Errors ({count})'**
  String batchPageErrorsDialogTitle(int count);

  /// No description provided for @batchPageErrorLine.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String batchPageErrorLine(int page);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pl',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
