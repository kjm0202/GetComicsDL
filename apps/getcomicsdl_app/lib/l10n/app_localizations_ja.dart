// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navSearchQueue => '検索 & キュー';

  @override
  String get navSearchQueueShort => '検索/キュー';

  @override
  String get navHistory => 'ダウンロード履歴';

  @override
  String get navHistoryShort => '履歴';

  @override
  String get navSettings => '設定';

  @override
  String get sidebarLibrary => 'ライブラリ';

  @override
  String get macosNativeUi => 'macOS Native UI';

  @override
  String get searchComicsPlaceholder => 'コミックを検索';

  @override
  String get searchTitleOrKeywordPlaceholder => 'タイトルまたはキーワード';

  @override
  String get clearSearchTooltip => '検索をクリア';

  @override
  String get searchButton => '検索';

  @override
  String get initializingMessage => 'ストレージとダウンロードキューを初期化しています...';

  @override
  String initializationError(String error) {
    return '初期化エラー: $error';
  }

  @override
  String get openFolderAction => 'フォルダを開く';

  @override
  String get confirm => 'OK';

  @override
  String get softwareUpdates => 'ソフトウェアアップデート';

  @override
  String get autoCheckUpdates => 'アップデートを自動的に確認';

  @override
  String get autoDownloadUpdates => 'アップデートを自動的にダウンロード';

  @override
  String get checkUpdatesNow => '今すぐアップデートを確認';

  @override
  String get upToDate => '最新バージョンを使用中です。';

  @override
  String get updatesUnavailable => 'アプリ内アップデートは配布版で利用できます。';

  @override
  String get updateSettingsError => 'アップデート機能を利用できません。もう一度お試しください。';

  @override
  String get installAndRestart => 'インストールして再起動';

  @override
  String get appUpdateFailed =>
      '更新に失敗しました。AppImage フォルダーへの書き込み権限を確認して、もう一度お試しください。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get delete => '削除';

  @override
  String get refresh => '更新';

  @override
  String get settingsLanguageSection => '言語';

  @override
  String get settingsAppLanguageTitle => 'アプリの言語';

  @override
  String get settingsAppLanguageSubtitle => '初回起動時は OS の言語に従います（未対応の言語は英語で表示）';

  @override
  String get languageSystem => 'システムのデフォルト';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => 'UI スタイル（プラットフォームネイティブテーマ）';

  @override
  String get settingsDesktopToolkitTitle => 'デスクトップ UI ツールキット';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'macOS（Cupertino Native）、Windows（Fluent UI）、Linux（Yaru）スタイルをリアルタイムで切り替えられます';

  @override
  String get settingsStorageSection => '保存先とファイル整理';

  @override
  String get settingsDefaultFolder => 'デフォルトの保存先フォルダ';

  @override
  String get settingsChooseFolder => 'フォルダを選択';

  @override
  String get settingsSelectThisFolder => 'このフォルダを選択';

  @override
  String get settingsFolderOrganizeRule => 'フォルダ整理ルール';

  @override
  String get settingsDuplicatePolicy => '重複ファイルの処理';

  @override
  String get organizeFlat => '単一フォルダ';

  @override
  String get organizeByQuery => '検索語別';

  @override
  String get organizeByPost => '投稿別';

  @override
  String get organizeByQueryAndPost => '検索語 / 投稿別';

  @override
  String get duplicateSkip => 'スキップ';

  @override
  String get duplicateOverwrite => '上書き';

  @override
  String get duplicateRename => '連番を付けて保存';

  @override
  String get settingsMultiConnSection => '高速マルチコネクションダウンロード';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return '同時ダウンロードファイル数: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'ファイルあたりの接続（スレッド）数: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'サーバーが Range 206 に対応している場合、ファイルを分割して並列ダウンロードします（HTTP 429 発生時は単一接続に自動切り替え）';

  @override
  String settingsMinSegmentedMb(int mb) {
    return '分割ダウンロードの最小ファイルサイズ: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup => '起動時に中断されたダウンロードを自動で再開する';

  @override
  String get settingsNotificationSection => 'ダウンロード完了通知';

  @override
  String get settingsNotificationMode => '通知モード';

  @override
  String get notificationBatchSummary => 'キュー完了時にまとめて通知';

  @override
  String get notificationPerFile => 'ファイル完了ごとに通知';

  @override
  String get notificationOff => 'オフ';

  @override
  String get settingsNotifyOnFailure => '失敗/DMCA 項目も通知に含める';

  @override
  String get settingsNotifyOnlyBackground =>
      'バックグラウンド時のみ OS 通知を表示（フォーカス時はアプリ内バナー）';

  @override
  String get settingsNotificationSound => '通知音を再生';

  @override
  String get settingsSendTestNotification => 'テスト通知を送信';

  @override
  String get testNotificationTitle => 'GetComicsDL テスト通知';

  @override
  String get testNotificationBody => 'ダウンロード完了の OS 通知は正常に動作しています。';

  @override
  String get settingsMirrorPrioritySection => 'ミラーの優先順位（ドラッグして並べ替え）';

  @override
  String get searchFieldPlaceholder => 'キーワード検索（例: Batman, Spider-Man, Saga）';

  @override
  String get searchToolbarPlaceholder => 'キーワード検索（Batman, Saga...）';

  @override
  String organizeDropdownLabel(String mode) {
    return '整理: $mode';
  }

  @override
  String get organizeToolbarLabel => 'フォルダ整理';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'フォルダ整理: $mode';
  }

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => '選択解除';

  @override
  String get selectAllTooltip => '読み込み済みの項目をすべて選択';

  @override
  String get deselectAllTooltip => 'すべての選択を解除';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$total 件中 $loaded 件';
  }

  @override
  String downloadSelectedWithCount(int count) {
    return '選択をダウンロード ($count ファイル)';
  }

  @override
  String get downloadSelectedLabel => '選択をダウンロード';

  @override
  String downloadSelectedTooltip(int count) {
    return '選択したファイルをダウンロード ($count 件)';
  }

  @override
  String get batchDownload => '一括ダウンロード';

  @override
  String get batchRunning => '一括ダウンロード中';

  @override
  String get batchDownloadTooltip => '現在の検索キーワードの全ページを自動で一括ダウンロード';

  @override
  String get enqueuedBannerTitle => 'ダウンロードキューに追加';

  @override
  String enqueuedBannerMessage(int count) {
    return '$count 件のファイルをダウンロードキューに追加しました。';
  }

  @override
  String get batchErrorBannerTitle => '一括ダウンロードエラー';

  @override
  String get emptySearchHintToolbar =>
      'ツールバーの検索欄 (⌘F) にキーワードを入力してコミックを検索してください。';

  @override
  String get emptySearchHintDefault => '上の検索欄にキーワードを入力してコミックを検索してください。';

  @override
  String noSearchResults(String query) {
    return '「$query」に一致する検索結果が見つかりませんでした。';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'さらに読み込む ($page/$totalPages ページ)';
  }

  @override
  String searchErrorMessage(String error) {
    return '検索中にエラーが発生しました: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return '追加ページの読み込みに失敗しました: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    return '$count ファイル選択中 · $organizeMode';
  }

  @override
  String get searchingStatus => '検索中...';

  @override
  String get openPostInBrowserTooltip => 'ブラウザで投稿を開く';

  @override
  String fileCountChip(int count) {
    return '$count ファイル';
  }

  @override
  String get downloadCompletedBadge => 'ダウンロード済み';

  @override
  String partialCompletedBadge(int completed, int total) {
    return '一部完了 ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge => '自動ミラーなし（ブラウザ/ログイン必要）';

  @override
  String get collapseFilesTooltip => 'ファイル一覧を折りたたむ';

  @override
  String get expandFilesTooltip => '展開してファイルを個別に選択';

  @override
  String get itemCompletedBadge => '完了';

  @override
  String downloadQueueTitle(int count) {
    return 'ダウンロードキュー ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return '失敗した項目をすべて再試行 ($count 件)';
  }

  @override
  String get retryAllFailedBannerTitle => '失敗した項目を再試行';

  @override
  String retryAllFailedBannerMessage(int count) {
    return '$count 件の項目をキューに再登録しました。';
  }

  @override
  String get pauseAllTooltip => 'すべて一時停止';

  @override
  String get resumeAllTooltip => 'すべて再開';

  @override
  String get cancelAllActiveTooltip => '実行中/待機中の項目をすべてキャンセル';

  @override
  String get cancelAllDialogTitle => 'ダウンロードキューをすべてキャンセル';

  @override
  String cancelAllDialogMessage(int count) {
    return '実行中または待機中の $count 件の項目をすべてキャンセルしますか？';
  }

  @override
  String get cancelAllConfirm => 'すべてキャンセル';

  @override
  String get clearCompletedTooltip => '完了/スキップ/キャンセル済みを消去';

  @override
  String queueProgressSummary(int done, int total) {
    return '処理済み $done / $total';
  }

  @override
  String get filterAll => 'すべて';

  @override
  String filterActive(int count) {
    return '実行中 ($count)';
  }

  @override
  String get filterQueuedPaused => '待機/一時停止';

  @override
  String get filterCompleted => '完了';

  @override
  String filterFailed(int count) {
    return '失敗/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'このステータスのダウンロードはありません。';

  @override
  String get pauseAction => '一時停止';

  @override
  String get resumeAction => '再開';

  @override
  String get cancelAction => 'キャンセル';

  @override
  String get failureDetailsAction => '失敗の詳細';

  @override
  String get browserAction => 'ブラウザ';

  @override
  String get retryAction => '再試行';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'ミラー試行履歴 — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'ブラウザで投稿を開く';

  @override
  String etaSeconds(int seconds) {
    return '残り$seconds秒';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '残り$minutes分$seconds秒';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '残り$hours時間$minutes分';
  }

  @override
  String get statusQueued => '待機中';

  @override
  String statusResolving(String host) {
    return 'リンク確認中 ($host)';
  }

  @override
  String get statusDownloadingFallback => 'ダウンロード中';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threadsスレッド';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 単一接続';
  }

  @override
  String statusCompleted(String host) {
    return '完了 ($host)';
  }

  @override
  String get statusPaused => '一時停止';

  @override
  String get statusSkippedDuplicate => 'スキップ（重複）';

  @override
  String get statusFailedDmca => 'DMCA / 削除済み';

  @override
  String get statusFailedBrowserRequired => 'ブラウザ認証が必要';

  @override
  String get statusFailedRetryable => '失敗（再試行可能）';

  @override
  String get statusCancelled => 'キャンセル済み';

  @override
  String get historySearchPlaceholder => 'ダウンロード履歴を検索...';

  @override
  String historyTotalCount(int count) {
    return '全 $count 件';
  }

  @override
  String get clearHistory => '履歴を消去';

  @override
  String get clearHistoryTooltip => 'すべての履歴を消去';

  @override
  String get clearHistoryDialogTitle => 'すべての履歴を消去';

  @override
  String get clearHistoryDialogMessage =>
      '完了したダウンロード履歴をすべて消去しますか？（保存済みのファイルは削除されません）';

  @override
  String get emptyHistory => '完了したダウンロード履歴はまだありません。';

  @override
  String get fileExistsBadge => 'ファイルあり';

  @override
  String get fileMovedOrDeletedBadge => '移動/削除済み';

  @override
  String get deleteHistoryTooltip => '履歴を削除';

  @override
  String get batchDialogTitle => '一括ダウンロード';

  @override
  String batchDialogQuery(String query) {
    return '検索語: 「$query」';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return '推定件数: 約 $items 件 · $pages ページ';
  }

  @override
  String get batchStartPage => '開始ページ';

  @override
  String get batchMaxPages => '最大ページ数';

  @override
  String get batchMaxPagesHint => 'すべて';

  @override
  String get batchMaxPosts => '最大投稿数';

  @override
  String get batchMaxPostsHint => '無制限';

  @override
  String get batchPerPage => '1ページあたりの件数 (1〜100)';

  @override
  String get batchPageDelayMs => 'ページリクエスト間隔 (ms)';

  @override
  String get batchOrganizeMode => 'フォルダ整理';

  @override
  String get batchSkipCompleted => 'ダウンロード済みの項目をスキップ';

  @override
  String get batchSkipUnsupported => '非対応ミラーのみの項目をスキップ';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return '保存先: $dir · 重複時の処理: $policy';
  }

  @override
  String get batchStartButton => '一括ダウンロードを開始';

  @override
  String get batchEmptyQueryError => '検索キーワードが空です。';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: $min 以上の整数を入力してください。';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: $min〜$max の整数を入力してください。';
  }

  @override
  String get batchPhaseIdle => '待機中';

  @override
  String get batchPhaseCrawling => '検索結果を収集中';

  @override
  String get batchPhaseDraining => '一括ダウンロード中';

  @override
  String get batchPhaseCompleted => '一括ダウンロード完了';

  @override
  String get batchPhaseCancelled => '一括キャンセル済み';

  @override
  String get batchPhaseFailed => '一括ダウンロードエラー';

  @override
  String batchBannerTitle(String query) {
    return '一括: 「$query」';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'ページエラー ($count)';
  }

  @override
  String get batchStopCrawling => '収集を停止';

  @override
  String get batchCancelButton => '一括キャンセル';

  @override
  String get batchCancelDialogTitle => '一括ダウンロードをキャンセル';

  @override
  String get batchCancelDialogMessage =>
      '検索結果の収集を停止し、この一括ダウンロードで残っている項目をすべてキャンセルしますか？';

  @override
  String get batchCancelConfirm => '一括キャンセル';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return 'ページ $fetched/$total · 検出 $posts投稿 / $filesファイル · キュー追加 $enqueued件';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return '完了 $completed · 実行/待機 $active · スキップ $skipped · 失敗 $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · キャンセル $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'ページ取得エラー ($count 件)';
  }

  @override
  String batchPageErrorLine(int page) {
    return '$page ページ';
  }
}
