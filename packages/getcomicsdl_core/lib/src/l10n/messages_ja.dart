import 'core_messages.dart';

const CoreMessages coreMessagesJa = _CoreMessagesJa();

final class _CoreMessagesJa extends CoreMessages {
  const _CoreMessagesJa();

  @override
  String get languageCode => 'ja';

  @override
  String get alreadyCompletedSkipped => 'すでにダウンロード済みです（スキップ）';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName は自動ダウンロード非対応です（ブラウザが必要）';

  @override
  String get duplicateFileExistsSkipped => '同名のファイルがすでに存在するためスキップしました';

  @override
  String get notificationDownloadCompleteTitle => 'ダウンロード完了';

  @override
  String get noDownloadLinksAvailable => '利用可能なダウンロードリンクがありません';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'DMCA または削除により、どの自動ミラーからもダウンロードできません';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'ログインまたはブラウザ認証が必要なミラーのみ残っています';

  @override
  String get notificationBatchEndedTitle => '一括ダウンロード終了';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      '成功: $completed件 · 失敗/DMCA: $failed件 · スキップ: $skipped件';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count件完了 ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '$count件スキップ（重複）';

  @override
  String notificationFailedCount(int count) => '$count件失敗/DMCA';

  @override
  String get notificationDownloadPartialFailTitle => 'ダウンロード完了（一部失敗）';

  @override
  String get batchPreparing => '一括検索を準備中';

  @override
  String get batchNoPagesFetched => '検索ページを取得できませんでした。';

  @override
  String get batchWaitingDownloads => 'キュー内のダウンロード完了を待機中';

  @override
  String batchDryRunEstimate(int count) => 'ダウンロード予定: $count件のファイル';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      '検索を停止しました。$enqueuedCount件をキューに追加';

  @override
  String get batchCompleted => '一括ダウンロード完了';

  @override
  String get batchCompletedWithPageErrors => '一部ページの取得に失敗 · 一括ダウンロード終了';

  @override
  String batchFailed(Object error) => '一括ダウンロード失敗: $error';

  @override
  String get batchCancelled => '一括ダウンロードをキャンセルしました。';

  @override
  String batchCancelFailed(Object error) => '一括ダウンロードのキャンセルに失敗: $error';

  @override
  String batchEndFailed(Object error) => '一括ダウンロードの終了処理に失敗: $error';

  @override
  String batchCrawlingPage(int page) => '$page ページを検索中';

  @override
  String batchPageFailed(int page) => '$page ページの取得に失敗';

  @override
  String batchPageFailedAbort(int page) =>
      '$page ページの取得に失敗したため検索を中止しました。';

  @override
  String batchPageNoResults(int page) => '$page ページに検索結果はありません。';

  @override
  String batchPageDone(int page) => '$page ページの処理完了';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '実行/待機中 $active件 · 一時停止 $paused件';

  @override
  String get batchTaskStreamClosed => 'ダウンロードタスクストリームが予期せず終了しました。';
}
