import 'core_messages.dart';

const CoreMessages coreMessagesZh = _CoreMessagesZh();

final class _CoreMessagesZh extends CoreMessages {
  const _CoreMessagesZh();

  @override
  String get languageCode => 'zh';

  @override
  String get alreadyCompletedSkipped => '已完成下载（已跳过）';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName 不支持自动下载（需使用浏览器）';

  @override
  String get duplicateFileExistsSkipped => '文件已存在，已跳过';

  @override
  String get notificationDownloadCompleteTitle => '下载完成';

  @override
  String get noDownloadLinksAvailable => '没有可用的下载链接';

  @override
  String get allMirrorsDmcaOrRemoved => '由于 DMCA 投诉或资源已被移除，所有自动镜像均无法下载';

  @override
  String get onlyBrowserAuthMirrorsRemain => '仅剩需要登录或浏览器验证的镜像';

  @override
  String get notificationBatchEndedTitle => '批量下载已结束';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      '成功 $completed 个 · 失败/DMCA $failed 个 · 跳过 $skipped 个';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '已完成 $count 个 ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '跳过重复 $count 个';

  @override
  String notificationFailedCount(int count) => '失败/DMCA $count 个';

  @override
  String get notificationDownloadPartialFailTitle => '下载完成（部分失败）';

  @override
  String get batchPreparing => '正在准备批量搜索';

  @override
  String get batchNoPagesFetched => '未能获取任何搜索页面。';

  @override
  String get batchWaitingDownloads => '正在等待队列中的下载完成';

  @override
  String batchDryRunEstimate(int count) => '预计下载 $count 个文件';

  @override
  String batchCrawlStopped(int enqueuedCount) => '搜索已停止，已入队 $enqueuedCount 个';

  @override
  String get batchCompleted => '批量下载完成';

  @override
  String get batchCompletedWithPageErrors => '部分页面获取失败 · 批量任务已结束';

  @override
  String batchFailed(Object error) => '批量任务失败：$error';

  @override
  String get batchCancelled => '已取消批量下载。';

  @override
  String batchCancelFailed(Object error) => '取消批量下载失败：$error';

  @override
  String batchEndFailed(Object error) => '结束批量任务失败：$error';

  @override
  String batchCrawlingPage(int page) => '正在搜索第 $page 页';

  @override
  String batchPageFailed(int page) => '获取第 $page 页失败';

  @override
  String batchPageFailedAbort(int page) => '获取第 $page 页失败，已中止搜索。';

  @override
  String batchPageNoResults(int page) => '第 $page 页没有搜索结果。';

  @override
  String batchPageDone(int page) => '第 $page 页处理完成';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '进行/排队 $active 个 · 已暂停 $paused 个';

  @override
  String get batchTaskStreamClosed => '下载任务流意外关闭。';
}
