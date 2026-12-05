// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navSearchQueue => '搜索与队列';

  @override
  String get navSearchQueueShort => '搜索/队列';

  @override
  String get navHistory => '下载历史';

  @override
  String get navHistoryShort => '历史';

  @override
  String get navSettings => '设置';

  @override
  String get sidebarLibrary => '资料库';

  @override
  String get macosNativeUi => 'macOS 原生界面';

  @override
  String get searchComicsPlaceholder => '搜索漫画';

  @override
  String get searchTitleOrKeywordPlaceholder => '标题或关键词';

  @override
  String get clearSearchTooltip => '清除搜索';

  @override
  String get searchButton => '搜索';

  @override
  String get initializingMessage => '正在初始化存储与下载队列...';

  @override
  String initializationError(String error) {
    return '初始化出错：$error';
  }

  @override
  String get openFolderAction => '打开文件夹';

  @override
  String get confirm => '确定';

  @override
  String get softwareUpdates => '软件更新';

  @override
  String get autoCheckUpdates => '自动检查更新';

  @override
  String get autoDownloadUpdates => '自动下载更新';

  @override
  String get checkUpdatesNow => '立即检查更新';

  @override
  String get upToDate => '当前已是最新版本。';

  @override
  String get updatesUnavailable => '发行版安装包支持应用内更新。';

  @override
  String get updateSettingsError => '无法访问更新程序，请重试。';

  @override
  String get installAndRestart => '安装并重启';

  @override
  String get appUpdateFailed => '更新失败。请检查 AppImage 文件夹的写入权限，然后重试。';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get delete => '删除';

  @override
  String get refresh => '刷新';

  @override
  String get settingsLanguageSection => '语言';

  @override
  String get settingsAppLanguageTitle => '应用语言';

  @override
  String get settingsAppLanguageSubtitle => '首次启动时跟随系统语言（不支持时默认显示英文）';

  @override
  String get languageSystem => '系统默认';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => '界面风格（平台原生主题）';

  @override
  String get settingsDesktopToolkitTitle => '桌面端 UI 工具包';

  @override
  String get settingsDesktopToolkitSubtitle =>
      '支持实时切换 macOS (Cupertino Native)、Windows (Fluent UI) 与 Linux (Yaru) 风格';

  @override
  String get settingsStorageSection => '存储路径与文件整理';

  @override
  String get settingsDefaultFolder => '默认下载文件夹';

  @override
  String get settingsChooseFolder => '选择文件夹';

  @override
  String get settingsSelectThisFolder => '选择此文件夹';

  @override
  String get settingsFolderOrganizeRule => '文件夹整理规则';

  @override
  String get settingsDuplicatePolicy => '重复文件处理策略';

  @override
  String get organizeFlat => '单一文件夹';

  @override
  String get organizeByQuery => '按搜索词';

  @override
  String get organizeByPost => '按帖子';

  @override
  String get organizeByQueryAndPost => '按搜索词/帖子';

  @override
  String get duplicateSkip => '跳过';

  @override
  String get duplicateOverwrite => '覆盖';

  @override
  String get duplicateRename => '编号重命名';

  @override
  String get settingsMultiConnSection => '高速多连接下载';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return '同时下载文件数：$count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return '单文件分段连接（线程）数：$count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      '服务器支持 Range 206 时启用并发分段下载（遇到 HTTP 429 时自动回退为单连接）';

  @override
  String settingsMinSegmentedMb(int mb) {
    return '启用分段下载的最小文件大小：$mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup => '启动时自动恢复未完成的下载';

  @override
  String get settingsNotificationSection => '下载完成通知';

  @override
  String get settingsNotificationMode => '通知方式';

  @override
  String get notificationBatchSummary => '队列全部完成时发送摘要';

  @override
  String get notificationPerFile => '每个文件完成时通知';

  @override
  String get notificationOff => '关闭';

  @override
  String get settingsNotifyOnFailure => '通知中包含失败/DMCA 项目';

  @override
  String get settingsNotifyOnlyBackground => '仅在窗口处于后台时显示系统通知（在前台时显示应用内横幅）';

  @override
  String get settingsNotificationSound => '播放提示音';

  @override
  String get settingsSendTestNotification => '发送测试通知';

  @override
  String get testNotificationTitle => 'GetComicsDL 测试通知';

  @override
  String get testNotificationBody => '下载完成系统通知功能运行正常。';

  @override
  String get settingsMirrorPrioritySection => '镜像优先级（拖动排序）';

  @override
  String get searchFieldPlaceholder => '搜索关键词（例如：Batman、Spider-Man、Saga）';

  @override
  String get searchToolbarPlaceholder => '搜索关键词 (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return '整理：$mode';
  }

  @override
  String get organizeToolbarLabel => '整理';

  @override
  String organizeToolbarTooltip(String mode) {
    return '文件夹整理：$mode';
  }

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String get selectAllTooltip => '全选当前已加载项';

  @override
  String get deselectAllTooltip => '清除所有选择';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '已加载 $loaded / $total 条结果';
  }

  @override
  String downloadSelectedWithCount(int count) {
    return '下载所选 ($count 个文件)';
  }

  @override
  String get downloadSelectedLabel => '下载所选';

  @override
  String downloadSelectedTooltip(int count) {
    return '下载所选 ($count 个文件)';
  }

  @override
  String get batchDownload => '批量下载';

  @override
  String get batchRunning => '批量下载中';

  @override
  String get batchDownloadTooltip => '自动批量下载当前搜索词的所有页面';

  @override
  String get enqueuedBannerTitle => '已添加到下载队列';

  @override
  String enqueuedBannerMessage(int count) {
    return '已将 $count 个文件添加到下载队列。';
  }

  @override
  String get batchErrorBannerTitle => '批量下载出错';

  @override
  String get emptySearchHintToolbar => '在顶部工具栏搜索框 (⌘F) 中输入关键词以查找漫画。';

  @override
  String get emptySearchHintDefault => '在上方搜索框中输入关键词以查找漫画。';

  @override
  String noSearchResults(String query) {
    return '未找到与“$query”相关的搜索结果。';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return '加载更多（第 $page/$totalPages 页）';
  }

  @override
  String searchErrorMessage(String error) {
    return '搜索时出错：$error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return '加载更多页面失败：$error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    return '已选择 $count 个文件 · $organizeMode';
  }

  @override
  String get searchingStatus => '正在搜索...';

  @override
  String get openPostInBrowserTooltip => '在浏览器中打开帖子';

  @override
  String fileCountChip(int count) {
    return '$count 个文件';
  }

  @override
  String get downloadCompletedBadge => '已下载';

  @override
  String partialCompletedBadge(int completed, int total) {
    return '部分完成 ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge => '无自动镜像（需浏览器/登录）';

  @override
  String get collapseFilesTooltip => '收起文件列表';

  @override
  String get expandFilesTooltip => '展开以选择单个文件';

  @override
  String get itemCompletedBadge => '已完成';

  @override
  String downloadQueueTitle(int count) {
    return '下载队列 ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return '重试全部失败项 ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => '正在重试失败项';

  @override
  String retryAllFailedBannerMessage(int count) {
    return '已将 $count 个项目重新加入队列。';
  }

  @override
  String get pauseAllTooltip => '全部暂停';

  @override
  String get resumeAllTooltip => '全部继续';

  @override
  String get cancelAllActiveTooltip => '取消所有进行中/排队中的项目';

  @override
  String get cancelAllDialogTitle => '取消整个下载队列';

  @override
  String cancelAllDialogMessage(int count) {
    return '确定要取消全部 $count 个正在进行或排队中的项目吗？';
  }

  @override
  String get cancelAllConfirm => '全部取消';

  @override
  String get clearCompletedTooltip => '清除已完成/已跳过/已取消项';

  @override
  String queueProgressSummary(int done, int total) {
    return '已处理 $done / $total';
  }

  @override
  String get filterAll => '全部';

  @override
  String filterActive(int count) {
    return '进行中 ($count)';
  }

  @override
  String get filterQueuedPaused => '排队/暂停';

  @override
  String get filterCompleted => '已完成';

  @override
  String filterFailed(int count) {
    return '失败/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => '当前状态下没有下载任务。';

  @override
  String get pauseAction => '暂停';

  @override
  String get resumeAction => '继续';

  @override
  String get cancelAction => '取消';

  @override
  String get failureDetailsAction => '失败详情';

  @override
  String get browserAction => '浏览器';

  @override
  String get retryAction => '重试';

  @override
  String failureDetailsTitle(String itemLabel) {
    return '镜像尝试记录 — $itemLabel';
  }

  @override
  String get openPostBrowserAction => '在浏览器中打开帖子';

  @override
  String etaSeconds(int seconds) {
    return '剩余 $seconds 秒';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '剩余 $minutes 分 $seconds 秒';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '剩余 $hours 小时 $minutes 分钟';
  }

  @override
  String get statusQueued => '排队中';

  @override
  String statusResolving(String host) {
    return '正在解析 ($host)';
  }

  @override
  String get statusDownloadingFallback => '正在下载';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads 线程';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 单线程';
  }

  @override
  String statusCompleted(String host) {
    return '已完成 ($host)';
  }

  @override
  String get statusPaused => '已暂停';

  @override
  String get statusSkippedDuplicate => '已跳过（重复）';

  @override
  String get statusFailedDmca => 'DMCA / 已移除';

  @override
  String get statusFailedBrowserRequired => '需浏览器验证';

  @override
  String get statusFailedRetryable => '失败（可重试）';

  @override
  String get statusCancelled => '已取消';

  @override
  String get historySearchPlaceholder => '搜索下载历史...';

  @override
  String historyTotalCount(int count) {
    return '共 $count 条';
  }

  @override
  String get clearHistory => '清空历史';

  @override
  String get clearHistoryTooltip => '清空全部历史记录';

  @override
  String get clearHistoryDialogTitle => '清空全部历史记录';

  @override
  String get clearHistoryDialogMessage => '确定要清空所有已完成的下载历史记录吗？（不会删除磁盘上已下载的文件）';

  @override
  String get emptyHistory => '暂无已完成的下载历史。';

  @override
  String get fileExistsBadge => '文件存在';

  @override
  String get fileMovedOrDeletedBadge => '已移动/删除';

  @override
  String get deleteHistoryTooltip => '删除记录';

  @override
  String get batchDialogTitle => '批量下载';

  @override
  String batchDialogQuery(String query) {
    return '搜索词：“$query”';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return '预计结果：约 $items 条 · $pages 页';
  }

  @override
  String get batchStartPage => '起始页';

  @override
  String get batchMaxPages => '最大页数';

  @override
  String get batchMaxPagesHint => '全部';

  @override
  String get batchMaxPosts => '最大帖子数';

  @override
  String get batchMaxPostsHint => '无限制';

  @override
  String get batchPerPage => '每页数量 (1–100)';

  @override
  String get batchPageDelayMs => '翻页请求间隔 (ms)';

  @override
  String get batchOrganizeMode => '文件夹整理方式';

  @override
  String get batchSkipCompleted => '跳过已完成的项目';

  @override
  String get batchSkipUnsupported => '跳过无自动下载镜像的项目';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return '保存至：$dir · 重复策略：$policy';
  }

  @override
  String get batchStartButton => '开始批量下载';

  @override
  String get batchEmptyQueryError => '搜索词不能为空。';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label：请输入 ≥ $min 的整数。';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label：请输入 $min 到 $max 之间的整数。';
  }

  @override
  String get batchPhaseIdle => '空闲';

  @override
  String get batchPhaseCrawling => '正在收集搜索结果';

  @override
  String get batchPhaseDraining => '正在批量下载';

  @override
  String get batchPhaseCompleted => '批量下载完成';

  @override
  String get batchPhaseCancelled => '批量下载已取消';

  @override
  String get batchPhaseFailed => '批量下载出错';

  @override
  String batchBannerTitle(String query) {
    return '批量下载：“$query”';
  }

  @override
  String batchPageErrorsButton(int count) {
    return '页面错误 ($count)';
  }

  @override
  String get batchStopCrawling => '停止收集';

  @override
  String get batchCancelButton => '取消批量下载';

  @override
  String get batchCancelDialogTitle => '取消批量下载';

  @override
  String get batchCancelDialogMessage => '确定要停止收集搜索结果并取消本次批量任务中剩余的所有下载吗？';

  @override
  String get batchCancelConfirm => '取消批量下载';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return '页面 $fetched/$total · 发现 $posts 个帖子 / $files 个文件 · 已入队 $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return '已完成 $completed · 进行/排队 $active · 已跳过 $skipped · 失败 $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · 已取消 $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return '批量页面获取错误 ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return '第 $page 页';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get navSearchQueue => '搜尋與佇列';

  @override
  String get navSearchQueueShort => '搜尋/佇列';

  @override
  String get navHistory => '下載紀錄';

  @override
  String get navHistoryShort => '紀錄';

  @override
  String get navSettings => '設定';

  @override
  String get sidebarLibrary => '資料庫';

  @override
  String get macosNativeUi => 'macOS 原生介面';

  @override
  String get searchComicsPlaceholder => '搜尋漫畫';

  @override
  String get searchTitleOrKeywordPlaceholder => '標題或關鍵字';

  @override
  String get clearSearchTooltip => '清除搜尋';

  @override
  String get searchButton => '搜尋';

  @override
  String get initializingMessage => '正在初始化儲存空間與下載佇列...';

  @override
  String initializationError(String error) {
    return '初始化錯誤：$error';
  }

  @override
  String get openFolderAction => '開啟資料夾';

  @override
  String get confirm => '確認';

  @override
  String get softwareUpdates => '軟體更新';

  @override
  String get autoCheckUpdates => '自動檢查更新';

  @override
  String get autoDownloadUpdates => '自動下載更新';

  @override
  String get checkUpdatesNow => '立即檢查更新';

  @override
  String get upToDate => '目前已是最新版本。';

  @override
  String get updatesUnavailable => '發行版安裝套件支援應用程式內更新。';

  @override
  String get updateSettingsError => '無法存取更新程式，請再試一次。';

  @override
  String get installAndRestart => '安裝並重新啟動';

  @override
  String get appUpdateFailed => '更新失敗。請檢查 AppImage 資料夾的寫入權限，然後再試一次。';

  @override
  String get cancel => '取消';

  @override
  String get close => '關閉';

  @override
  String get delete => '刪除';

  @override
  String get refresh => '重新整理';

  @override
  String get settingsLanguageSection => '語言';

  @override
  String get settingsAppLanguageTitle => '應用程式語言';

  @override
  String get settingsAppLanguageSubtitle => '首次啟動時依作業系統語言自動設定（不支援時預設顯示英文）';

  @override
  String get languageSystem => '系統預設';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => '介面風格（平台原生主題）';

  @override
  String get settingsDesktopToolkitTitle => '桌面 UI 工具組';

  @override
  String get settingsDesktopToolkitSubtitle =>
      '即時切換 macOS (Cupertino Native)、Windows (Fluent UI) 與 Linux (Yaru) 風格';

  @override
  String get settingsStorageSection => '儲存路徑與檔案整理';

  @override
  String get settingsDefaultFolder => '預設下載資料夾';

  @override
  String get settingsChooseFolder => '選擇資料夾';

  @override
  String get settingsSelectThisFolder => '選擇此資料夾';

  @override
  String get settingsFolderOrganizeRule => '資料夾整理規則';

  @override
  String get settingsDuplicatePolicy => '重複檔案處理方式';

  @override
  String get organizeFlat => '單一資料夾';

  @override
  String get organizeByQuery => '依搜尋詞';

  @override
  String get organizeByPost => '依貼文';

  @override
  String get organizeByQueryAndPost => '依搜尋詞 / 貼文';

  @override
  String get duplicateSkip => '略過';

  @override
  String get duplicateOverwrite => '覆寫';

  @override
  String get duplicateRename => '加上編號重新命名';

  @override
  String get settingsMultiConnSection => '高速多連線下載';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return '同時下載檔案數：$count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return '單一檔案連線（執行緒）數：$count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      '當伺服器支援 Range 206 時進行分段平行下載（遇到 HTTP 429 時自動降回單連線）';

  @override
  String settingsMinSegmentedMb(int mb) {
    return '分段下載最小檔案大小：$mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup => '啟動時自動繼續中斷的下載';

  @override
  String get settingsNotificationSection => '下載完成通知';

  @override
  String get settingsNotificationMode => '通知模式';

  @override
  String get notificationBatchSummary => '佇列全部完成時彙總通知';

  @override
  String get notificationPerFile => '每個檔案完成時通知';

  @override
  String get notificationOff => '關閉';

  @override
  String get settingsNotifyOnFailure => '通知包含失敗/DMCA 項目';

  @override
  String get settingsNotifyOnlyBackground => '僅在視窗處於背景時顯示系統通知（前景時顯示應用程式內橫幅）';

  @override
  String get settingsNotificationSound => '播放通知音效';

  @override
  String get settingsSendTestNotification => '傳送測試通知';

  @override
  String get testNotificationTitle => 'GetComicsDL 測試通知';

  @override
  String get testNotificationBody => '下載完成的系統通知運作正常。';

  @override
  String get settingsMirrorPrioritySection => '鏡像站優先順序（拖曳調整順序）';

  @override
  String get searchFieldPlaceholder => '搜尋關鍵字（例如：Batman、Spider-Man、Saga）';

  @override
  String get searchToolbarPlaceholder => '搜尋關鍵字 (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return '整理：$mode';
  }

  @override
  String get organizeToolbarLabel => '整理';

  @override
  String organizeToolbarTooltip(String mode) {
    return '整理方式：$mode';
  }

  @override
  String get selectAll => '全選';

  @override
  String get deselectAll => '取消全選';

  @override
  String get selectAllTooltip => '選取所有已載入的項目';

  @override
  String get deselectAllTooltip => '清除所有選取項目';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded / $total 筆結果';
  }

  @override
  String downloadSelectedWithCount(int count) {
    return '下載所選 ($count 個檔案)';
  }

  @override
  String get downloadSelectedLabel => '下載所選';

  @override
  String downloadSelectedTooltip(int count) {
    return '下載所選 ($count 個檔案)';
  }

  @override
  String get batchDownload => '批次下載';

  @override
  String get batchRunning => '批次進行中';

  @override
  String get batchDownloadTooltip => '自動批次下載目前搜尋關鍵字的所有頁面';

  @override
  String get enqueuedBannerTitle => '已加入下載佇列';

  @override
  String enqueuedBannerMessage(int count) {
    return '已將 $count 個檔案加入下載佇列。';
  }

  @override
  String get batchErrorBannerTitle => '批次下載錯誤';

  @override
  String get emptySearchHintToolbar => '在工具列搜尋欄 (⌘F) 輸入關鍵字以搜尋漫畫。';

  @override
  String get emptySearchHintDefault => '在上方搜尋欄輸入關鍵字以搜尋漫畫。';

  @override
  String noSearchResults(String query) {
    return '找不到「$query」的搜尋結果。';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return '載入更多（第 $page/$totalPages 頁）';
  }

  @override
  String searchErrorMessage(String error) {
    return '搜尋時發生錯誤：$error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return '載入更多頁面失敗：$error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    return '已選取 $count 個檔案 · $organizeMode';
  }

  @override
  String get searchingStatus => '搜尋中...';

  @override
  String get openPostInBrowserTooltip => '在瀏覽器中開啟貼文';

  @override
  String fileCountChip(int count) {
    return '$count 個檔案';
  }

  @override
  String get downloadCompletedBadge => '已下載';

  @override
  String partialCompletedBadge(int completed, int total) {
    return '部分完成 ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge => '無自動鏡像站（需瀏覽器/登入）';

  @override
  String get collapseFilesTooltip => '收合檔案清單';

  @override
  String get expandFilesTooltip => '展開以選取個別檔案';

  @override
  String get itemCompletedBadge => '已完成';

  @override
  String downloadQueueTitle(int count) {
    return '下載佇列 ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return '重試所有失敗項目 ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => '正在重試失敗項目';

  @override
  String retryAllFailedBannerMessage(int count) {
    return '已將 $count 個項目重新加入佇列。';
  }

  @override
  String get pauseAllTooltip => '全部暫停';

  @override
  String get resumeAllTooltip => '全部繼續';

  @override
  String get cancelAllActiveTooltip => '取消所有進行中/排隊中的項目';

  @override
  String get cancelAllDialogTitle => '取消整個下載佇列';

  @override
  String cancelAllDialogMessage(int count) {
    return '確定要取消全部 $count 個進行中或排隊中的項目嗎？';
  }

  @override
  String get cancelAllConfirm => '全部取消';

  @override
  String get clearCompletedTooltip => '清除已完成/已略過/已取消的項目';

  @override
  String queueProgressSummary(int done, int total) {
    return '已處理 $done / $total';
  }

  @override
  String get filterAll => '全部';

  @override
  String filterActive(int count) {
    return '進行中 ($count)';
  }

  @override
  String get filterQueuedPaused => '排隊/暫停';

  @override
  String get filterCompleted => '已完成';

  @override
  String filterFailed(int count) {
    return '失敗/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => '此狀態下沒有下載項目。';

  @override
  String get pauseAction => '暫停';

  @override
  String get resumeAction => '繼續';

  @override
  String get cancelAction => '取消';

  @override
  String get failureDetailsAction => '失敗詳情';

  @override
  String get browserAction => '瀏覽器';

  @override
  String get retryAction => '重試';

  @override
  String failureDetailsTitle(String itemLabel) {
    return '鏡像站嘗試紀錄 — $itemLabel';
  }

  @override
  String get openPostBrowserAction => '在瀏覽器中開啟貼文';

  @override
  String etaSeconds(int seconds) {
    return '剩餘 $seconds 秒';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '剩餘 $minutes 分 $seconds 秒';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '剩餘 $hours 小時 $minutes 分';
  }

  @override
  String get statusQueued => '排隊中';

  @override
  String statusResolving(String host) {
    return '解析中 ($host)';
  }

  @override
  String get statusDownloadingFallback => '下載中';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads 執行緒';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 單連線';
  }

  @override
  String statusCompleted(String host) {
    return '已完成 ($host)';
  }

  @override
  String get statusPaused => '已暫停';

  @override
  String get statusSkippedDuplicate => '已略過（重複）';

  @override
  String get statusFailedDmca => 'DMCA / 已移除';

  @override
  String get statusFailedBrowserRequired => '需瀏覽器驗證';

  @override
  String get statusFailedRetryable => '失敗（可重試）';

  @override
  String get statusCancelled => '已取消';

  @override
  String get historySearchPlaceholder => '搜尋下載紀錄...';

  @override
  String historyTotalCount(int count) {
    return '共 $count 筆';
  }

  @override
  String get clearHistory => '清除紀錄';

  @override
  String get clearHistoryTooltip => '清除所有紀錄';

  @override
  String get clearHistoryDialogTitle => '清除所有下載紀錄';

  @override
  String get clearHistoryDialogMessage => '確定要清除所有已完成的下載紀錄嗎？（不會刪除磁碟上的已下載檔案）';

  @override
  String get emptyHistory => '尚無已完成的下載紀錄。';

  @override
  String get fileExistsBadge => '檔案存在';

  @override
  String get fileMovedOrDeletedBadge => '已移動/刪除';

  @override
  String get deleteHistoryTooltip => '刪除紀錄';

  @override
  String get batchDialogTitle => '批次下載';

  @override
  String batchDialogQuery(String query) {
    return '搜尋關鍵字：「$query」';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return '預估結果：約 $items 筆 · $pages 頁';
  }

  @override
  String get batchStartPage => '起始頁碼';

  @override
  String get batchMaxPages => '最大頁數';

  @override
  String get batchMaxPagesHint => '全部';

  @override
  String get batchMaxPosts => '最大貼文數';

  @override
  String get batchMaxPostsHint => '無限制';

  @override
  String get batchPerPage => '每頁筆數 (1–100)';

  @override
  String get batchPageDelayMs => '頁面請求間隔 (ms)';

  @override
  String get batchOrganizeMode => '資料夾整理方式';

  @override
  String get batchSkipCompleted => '略過已下載完成的項目';

  @override
  String get batchSkipUnsupported => '略過僅含不支援鏡像站的項目';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return '儲存位置：$dir · 重複處理：$policy';
  }

  @override
  String get batchStartButton => '開始批次下載';

  @override
  String get batchEmptyQueryError => '搜尋關鍵字不能為空。';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label：請輸入 ≥ $min 的整數。';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label：請輸入介於 $min 至 $max 的整數。';
  }

  @override
  String get batchPhaseIdle => '閒置';

  @override
  String get batchPhaseCrawling => '正在收集搜尋結果';

  @override
  String get batchPhaseDraining => '正在批次下載';

  @override
  String get batchPhaseCompleted => '批次完成';

  @override
  String get batchPhaseCancelled => '批次已取消';

  @override
  String get batchPhaseFailed => '批次錯誤';

  @override
  String batchBannerTitle(String query) {
    return '批次：「$query」';
  }

  @override
  String batchPageErrorsButton(int count) {
    return '頁面錯誤 ($count)';
  }

  @override
  String get batchStopCrawling => '停止收集';

  @override
  String get batchCancelButton => '取消批次';

  @override
  String get batchCancelDialogTitle => '取消批次下載';

  @override
  String get batchCancelDialogMessage => '確定要停止收集搜尋結果，並取消此批次中所有剩餘的下載嗎？';

  @override
  String get batchCancelConfirm => '取消批次';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return '第 $fetched/$total 頁 · 找到 $posts 則貼文 / $files 個檔案 · 已排入 $enqueued 項';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return '完成 $completed · 進行/排隊 $active · 略過 $skipped · 失敗 $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · 已取消 $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return '批次頁面擷取錯誤 ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return '第 $page 頁';
  }
}
