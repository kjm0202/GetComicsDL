import 'core_messages.dart';

const CoreMessages coreMessagesZhHant = _CoreMessagesZhHant();

final class _CoreMessagesZhHant extends CoreMessages {
  const _CoreMessagesZhHant();

  @override
  String get languageCode => 'zh_Hant';

  @override
  String get alreadyCompletedSkipped => '已下載完成（已略過）';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName 不支援自動下載（需使用瀏覽器）';

  @override
  String get duplicateFileExistsSkipped => '因相同檔案已存在而略過';

  @override
  String get notificationDownloadCompleteTitle => '下載完成';

  @override
  String get noDownloadLinksAvailable => '沒有可用的下載連結';

  @override
  String get allMirrorsDmcaOrRemoved => '因 DMCA 或遭移除，無法從任何自動鏡像站下載';

  @override
  String get onlyBrowserAuthMirrorsRemain => '僅剩需要登入或瀏覽器驗證的鏡像站';

  @override
  String get notificationBatchEndedTitle => '批次下載結束';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      '成功 $completed 項 · 失敗/DMCA $failed 項 · 略過 $skipped 項';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '已完成 $count 項 ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '重複略過 $count 項';

  @override
  String notificationFailedCount(int count) => '失敗/DMCA $count 項';

  @override
  String get notificationDownloadPartialFailTitle => '下載完成（部分失敗）';

  @override
  String get batchPreparing => '正在準備批次搜尋';

  @override
  String get batchNoPagesFetched => '未能擷取任何搜尋頁面。';

  @override
  String get batchWaitingDownloads => '正在等待佇列中的下載完成';

  @override
  String batchDryRunEstimate(int count) => '預估將下載 $count 個檔案';

  @override
  String batchCrawlStopped(int enqueuedCount) => '已停止搜尋，已排入佇列 $enqueuedCount 項';

  @override
  String get batchCompleted => '批次處理完成';

  @override
  String get batchCompletedWithPageErrors => '部分頁面擷取失敗 · 批次處理結束';

  @override
  String batchFailed(Object error) => '批次處理失敗：$error';

  @override
  String get batchCancelled => '已取消批次下載。';

  @override
  String batchCancelFailed(Object error) => '取消批次下載失敗：$error';

  @override
  String batchEndFailed(Object error) => '結束批次處理失敗：$error';

  @override
  String batchCrawlingPage(int page) => '正在搜尋第 $page 頁';

  @override
  String batchPageFailed(int page) => '第 $page 頁擷取失敗';

  @override
  String batchPageFailedAbort(int page) => '第 $page 頁擷取失敗，已中止搜尋。';

  @override
  String batchPageNoResults(int page) => '第 $page 頁沒有搜尋結果。';

  @override
  String batchPageDone(int page) => '第 $page 頁處理完成';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '進行/排隊中 $active 項 · 已暫停 $paused 項';

  @override
  String get batchTaskStreamClosed => '下載任務串流意外關閉。';
}
