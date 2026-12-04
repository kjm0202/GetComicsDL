import 'core_messages.dart';

const CoreMessages coreMessagesKo = _CoreMessagesKo();

final class _CoreMessagesKo extends CoreMessages {
  const _CoreMessagesKo();

  @override
  String get languageCode => 'ko';

  @override
  String get alreadyCompletedSkipped => '이미 다운로드 완료된 항목입니다 (건너뜀)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName은(는) 자동 다운로드 미지원(브라우저 필요)';

  @override
  String get duplicateFileExistsSkipped => '동일 파일이 이미 존재하여 건너뛰었습니다';

  @override
  String get notificationDownloadCompleteTitle => '다운로드 완료';

  @override
  String get noDownloadLinksAvailable => '사용 가능한 다운로드 링크가 없습니다';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'DMCA 또는 삭제로 인해 모든 자동 미러에서 다운로드할 수 없습니다';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      '로그인/브라우저 인증이 필요한 미러만 남아 있습니다';

  @override
  String get notificationBatchEndedTitle => '다운로드 배치 종료';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      '성공 $completed개 · 실패/DMCA $failed개 · 건너뜀 $skipped개';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '완료 $count개 ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '중복 건너뜀 $count개';

  @override
  String notificationFailedCount(int count) => '실패/DMCA $count개';

  @override
  String get notificationDownloadPartialFailTitle => '다운로드 완료 (일부 실패)';

  @override
  String get batchPreparing => '배치 검색 준비 중';

  @override
  String get batchNoPagesFetched => '검색 페이지를 조회하지 못했습니다.';

  @override
  String get batchWaitingDownloads => '등록된 다운로드 작업 종료 대기 중';

  @override
  String batchDryRunEstimate(int count) => '예상 다운로드 $count개';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      '검색을 중단했습니다. 등록 $enqueuedCount개';

  @override
  String get batchCompleted => '배치 처리 완료';

  @override
  String get batchCompletedWithPageErrors => '일부 페이지 조회 실패 · 배치 처리 종료';

  @override
  String batchFailed(Object error) => '배치 처리 실패: $error';

  @override
  String get batchCancelled => '배치 다운로드를 취소했습니다.';

  @override
  String batchCancelFailed(Object error) => '배치 다운로드 취소 실패: $error';

  @override
  String batchEndFailed(Object error) => '배치 종료 처리 실패: $error';

  @override
  String batchCrawlingPage(int page) => '$page 페이지 검색 중';

  @override
  String batchPageFailed(int page) => '$page 페이지 조회 실패';

  @override
  String batchPageFailedAbort(int page) =>
      '$page 페이지 조회 실패로 검색을 중단했습니다.';

  @override
  String batchPageNoResults(int page) => '$page 페이지에 검색 결과가 없습니다.';

  @override
  String batchPageDone(int page) => '$page 페이지 처리 완료';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '다운로드 대기 $active개 · 일시정지 $paused개';

  @override
  String get batchTaskStreamClosed => '다운로드 작업 스트림이 종료되었습니다.';
}
