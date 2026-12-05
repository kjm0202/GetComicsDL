// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get navSearchQueue => '검색 & 큐';

  @override
  String get navSearchQueueShort => '검색/큐';

  @override
  String get navHistory => '다운로드 이력';

  @override
  String get navHistoryShort => '이력';

  @override
  String get navSettings => '설정';

  @override
  String get sidebarLibrary => '보관함';

  @override
  String get macosNativeUi => 'macOS Native UI';

  @override
  String get searchComicsPlaceholder => '만화 검색';

  @override
  String get searchTitleOrKeywordPlaceholder => '제목 또는 키워드';

  @override
  String get clearSearchTooltip => '검색어 지우기';

  @override
  String get searchButton => '검색';

  @override
  String get initializingMessage => '저장소 및 다운로드 큐를 초기화하는 중...';

  @override
  String initializationError(String error) {
    return '초기화 오류: $error';
  }

  @override
  String get openFolderAction => '폴더 열기';

  @override
  String get confirm => '확인';

  @override
  String get softwareUpdates => '소프트웨어 업데이트';

  @override
  String get autoCheckUpdates => '자동으로 업데이트 확인';

  @override
  String get autoDownloadUpdates => '자동으로 업데이트 다운로드';

  @override
  String get checkUpdatesNow => '지금 업데이트 확인';

  @override
  String get upToDate => '최신 버전을 사용 중입니다.';

  @override
  String get updatesUnavailable => '배포용 설치 파일에서 앱 내 업데이트를 사용할 수 있습니다.';

  @override
  String get updateSettingsError => '업데이트 기능을 사용할 수 없습니다. 다시 시도하세요.';

  @override
  String get installAndRestart => '설치 후 재시작';

  @override
  String get appUpdateFailed =>
      '업데이트에 실패했습니다. AppImage 폴더에 쓰기 권한이 있는지 확인한 뒤 다시 시도하세요.';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get delete => '삭제';

  @override
  String get refresh => '새로고침';

  @override
  String get settingsLanguageSection => '언어';

  @override
  String get settingsAppLanguageTitle => '앱 언어';

  @override
  String get settingsAppLanguageSubtitle =>
      '첫 실행 시 OS 언어를 따르며 미지원 언어는 영어로 표시됩니다';

  @override
  String get languageSystem => '시스템 기본값';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => 'UI 스타일 (플랫폼 네이티브 테마)';

  @override
  String get settingsDesktopToolkitTitle => '데스크톱 UI 툴킷';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'macOS(Cupertino Native) / Windows(Fluent UI) / Linux(Yaru) 스타일을 실시간 전환할 수 있습니다';

  @override
  String get settingsStorageSection => '저장 경로 및 파일 정리';

  @override
  String get settingsDefaultFolder => '기본 저장 폴더';

  @override
  String get settingsChooseFolder => '폴더 선택';

  @override
  String get settingsSelectThisFolder => '이 폴더 선택';

  @override
  String get settingsFolderOrganizeRule => '폴더 자동 정리 규칙';

  @override
  String get settingsDuplicatePolicy => '중복 파일 처리';

  @override
  String get organizeFlat => '단일 폴더';

  @override
  String get organizeByQuery => '검색어별 폴더';

  @override
  String get organizeByPost => '게시물별 폴더';

  @override
  String get organizeByQueryAndPost => '검색어/게시물별 폴더';

  @override
  String get duplicateSkip => '건너뛰기';

  @override
  String get duplicateOverwrite => '덮어쓰기';

  @override
  String get duplicateRename => '번호 붙여 저장';

  @override
  String get settingsMultiConnSection => '고속 멀티 커넥션 다운로드';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return '동시 다운로드 파일 수: $count개';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return '파일당 분할 커넥션(스레드) 수: $count개';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Range 206 지원 서버에서 파일을 분할 병렬 다운로드합니다 (429 발생 시 자동 단일 전환)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return '분할 다운로드 최소 파일 크기: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup => '앱 시작 시 중단된 다운로드 자동 재개';

  @override
  String get settingsNotificationSection => '다운로드 완료 알림';

  @override
  String get settingsNotificationMode => '알림 방식';

  @override
  String get notificationBatchSummary => '전체 큐 완료 시 요약 알림';

  @override
  String get notificationPerFile => '파일 완료마다 개별 알림';

  @override
  String get notificationOff => '알림 끄기';

  @override
  String get settingsNotifyOnFailure => '실패/DMCA 항목도 알림에 포함';

  @override
  String get settingsNotifyOnlyBackground =>
      '창이 백그라운드일 때만 OS 알림 표시 (포커스 시 인앱 배너)';

  @override
  String get settingsNotificationSound => '알림음 재생';

  @override
  String get settingsSendTestNotification => '테스트 알림 보내기';

  @override
  String get testNotificationTitle => 'GetComicsDL 테스트 알림';

  @override
  String get testNotificationBody => '다운로드 완료 OS 알림이 정상 작동합니다.';

  @override
  String get settingsMirrorPrioritySection => '미러 우선순위 (드래그하여 순서 변경)';

  @override
  String get searchFieldPlaceholder => '키워드 검색 (예: Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => '키워드 검색 (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return '정리: $mode';
  }

  @override
  String get organizeToolbarLabel => '폴더 정리';

  @override
  String organizeToolbarTooltip(String mode) {
    return '폴더 정리: $mode';
  }

  @override
  String get selectAll => '전체 선택';

  @override
  String get deselectAll => '선택 해제';

  @override
  String get selectAllTooltip => '로드된 목록 전체 선택';

  @override
  String get deselectAllTooltip => '전체 선택 해제';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '총 $total건 중 $loaded건';
  }

  @override
  String downloadSelectedWithCount(int count) {
    return '선택 다운로드 ($count개 파일)';
  }

  @override
  String get downloadSelectedLabel => '선택 다운로드';

  @override
  String downloadSelectedTooltip(int count) {
    return '선택 다운로드 ($count개 파일)';
  }

  @override
  String get batchDownload => '배치 다운로드';

  @override
  String get batchRunning => '배치 진행 중';

  @override
  String get batchDownloadTooltip => '현재 검색어의 모든 페이지를 자동으로 일괄 다운로드';

  @override
  String get enqueuedBannerTitle => '다운로드 큐 추가';

  @override
  String enqueuedBannerMessage(int count) {
    return '$count개 파일을 다운로드 큐에 추가했습니다.';
  }

  @override
  String get batchErrorBannerTitle => '배치 다운로드 오류';

  @override
  String get emptySearchHintToolbar => '상단 툴바 검색창(⌘F)에 키워드를 입력해 만화를 검색하세요.';

  @override
  String get emptySearchHintDefault => '상단 검색창에 키워드를 입력해 만화를 검색하세요.';

  @override
  String noSearchResults(String query) {
    return '\"$query\"에 대한 검색 결과가 없습니다.';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return '더 불러오기 ($page/$totalPages 페이지)';
  }

  @override
  String searchErrorMessage(String error) {
    return '검색 중 오류가 발생했습니다: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return '추가 페이지를 불러오지 못했습니다: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    return '$count개 파일 선택됨 · $organizeMode';
  }

  @override
  String get searchingStatus => '검색 중...';

  @override
  String get openPostInBrowserTooltip => '브라우저에서 게시물 열기';

  @override
  String fileCountChip(int count) {
    return '파일 $count개';
  }

  @override
  String get downloadCompletedBadge => '다운로드 완료';

  @override
  String partialCompletedBadge(int completed, int total) {
    return '일부 완료 ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge => '자동 미러 없음 (브라우저/로그인 필요)';

  @override
  String get collapseFilesTooltip => '파일 목록 접기';

  @override
  String get expandFilesTooltip => '개별 파일 선택 펼치기';

  @override
  String get itemCompletedBadge => '완료됨';

  @override
  String downloadQueueTitle(int count) {
    return '다운로드 큐 ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return '실패 항목 모두 재시도 ($count건)';
  }

  @override
  String get retryAllFailedBannerTitle => '실패 항목 재시도';

  @override
  String retryAllFailedBannerMessage(int count) {
    return '$count개 항목을 다시 큐에 등록했습니다.';
  }

  @override
  String get pauseAllTooltip => '모두 일시정지';

  @override
  String get resumeAllTooltip => '모두 재개';

  @override
  String get cancelAllActiveTooltip => '진행/대기 항목 모두 취소';

  @override
  String get cancelAllDialogTitle => '다운로드 큐 전체 취소';

  @override
  String cancelAllDialogMessage(int count) {
    return '진행 중이거나 대기 중인 $count개 항목을 모두 취소할까요?';
  }

  @override
  String get cancelAllConfirm => '모두 취소';

  @override
  String get clearCompletedTooltip => '완료/건너뜀/취소 정리';

  @override
  String queueProgressSummary(int done, int total) {
    return '처리 완료 $done / $total건';
  }

  @override
  String get filterAll => '전체';

  @override
  String filterActive(int count) {
    return '진행 중 ($count)';
  }

  @override
  String get filterQueuedPaused => '대기/정지';

  @override
  String get filterCompleted => '완료';

  @override
  String filterFailed(int count) {
    return '실패/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => '해당 상태의 다운로드가 없습니다.';

  @override
  String get pauseAction => '일시정지';

  @override
  String get resumeAction => '재개';

  @override
  String get cancelAction => '취소';

  @override
  String get failureDetailsAction => '실패 상세';

  @override
  String get browserAction => '브라우저';

  @override
  String get retryAction => '재시도';

  @override
  String failureDetailsTitle(String itemLabel) {
    return '미러 시도 내역 — $itemLabel';
  }

  @override
  String get openPostBrowserAction => '게시물 브라우저 열기';

  @override
  String etaSeconds(int seconds) {
    return '$seconds초 남음';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '$minutes분 $seconds초 남음';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분 남음';
  }

  @override
  String get statusQueued => '대기 중';

  @override
  String statusResolving(String host) {
    return '링크 확인 ($host)';
  }

  @override
  String get statusDownloadingFallback => '다운로드';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads스레드';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 단일';
  }

  @override
  String statusCompleted(String host) {
    return '완료 ($host)';
  }

  @override
  String get statusPaused => '일시정지';

  @override
  String get statusSkippedDuplicate => '중복 건너뜀';

  @override
  String get statusFailedDmca => 'DMCA / 삭제됨';

  @override
  String get statusFailedBrowserRequired => '브라우저 인증 필요';

  @override
  String get statusFailedRetryable => '실패 (재시도 가능)';

  @override
  String get statusCancelled => '취소됨';

  @override
  String get historySearchPlaceholder => '다운로드 이력 검색...';

  @override
  String historyTotalCount(int count) {
    return '총 $count건';
  }

  @override
  String get clearHistory => '이력 비우기';

  @override
  String get clearHistoryTooltip => '이력 전체 삭제';

  @override
  String get clearHistoryDialogTitle => '이력 전체 삭제';

  @override
  String get clearHistoryDialogMessage =>
      '다운로드 완료 이력을 모두 삭제할까요? (실제 저장된 파일은 삭제되지 않습니다)';

  @override
  String get emptyHistory => '다운로드 완료 이력이 없습니다.';

  @override
  String get fileExistsBadge => '파일 있음';

  @override
  String get fileMovedOrDeletedBadge => '이동/삭제됨';

  @override
  String get deleteHistoryTooltip => '이력 삭제';

  @override
  String get batchDialogTitle => '배치 다운로드';

  @override
  String batchDialogQuery(String query) {
    return '검색어: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return '예상 검색 결과: 약 $items건 · $pages페이지';
  }

  @override
  String get batchStartPage => '시작 페이지';

  @override
  String get batchMaxPages => '최대 페이지 수';

  @override
  String get batchMaxPagesHint => '전체';

  @override
  String get batchMaxPosts => '최대 게시물 수';

  @override
  String get batchMaxPostsHint => '무제한';

  @override
  String get batchPerPage => '페이지당 수 (1~100)';

  @override
  String get batchPageDelayMs => '페이지 요청 간격 (ms)';

  @override
  String get batchOrganizeMode => '폴더 정리 방식';

  @override
  String get batchSkipCompleted => '이미 다운로드 완료된 항목 건너뛰기';

  @override
  String get batchSkipUnsupported => '자동 다운로드 불가 미러만 있는 항목 건너뛰기';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return '저장 위치: $dir · 중복 정책: $policy';
  }

  @override
  String get batchStartButton => '배치 다운로드 시작';

  @override
  String get batchEmptyQueryError => '검색어가 비어 있습니다.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: $min 이상의 정수를 입력하세요.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: $min~$max의 정수를 입력하세요.';
  }

  @override
  String get batchPhaseIdle => '대기';

  @override
  String get batchPhaseCrawling => '검색 결과 수집 중';

  @override
  String get batchPhaseDraining => '배치 다운로드 진행 중';

  @override
  String get batchPhaseCompleted => '배치 완료';

  @override
  String get batchPhaseCancelled => '배치 취소됨';

  @override
  String get batchPhaseFailed => '배치 오류';

  @override
  String batchBannerTitle(String query) {
    return '배치: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return '페이지 오류 ($count)';
  }

  @override
  String get batchStopCrawling => '수집 중단';

  @override
  String get batchCancelButton => '배치 취소';

  @override
  String get batchCancelDialogTitle => '배치 다운로드 취소';

  @override
  String get batchCancelDialogMessage => '검색 결과 수집과 현재 배치의 남은 다운로드를 모두 취소할까요?';

  @override
  String get batchCancelConfirm => '취소하기';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return '페이지 $fetched/$total · 발견 $posts게시물 / $files파일 · 큐 등록 $enqueued개';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return '완료 $completed · 진행/대기 $active · 건너뜀 $skipped · 실패 $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · 취소 $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return '배치 페이지 수집 오류 ($count건)';
  }

  @override
  String batchPageErrorLine(int page) {
    return '$page페이지';
  }
}
