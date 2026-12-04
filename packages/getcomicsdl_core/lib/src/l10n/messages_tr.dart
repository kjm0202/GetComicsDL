import 'core_messages.dart';

const CoreMessages coreMessagesTr = _CoreMessagesTr();

final class _CoreMessagesTr extends CoreMessages {
  const _CoreMessagesTr();

  @override
  String get languageCode => 'tr';

  @override
  String get alreadyCompletedSkipped => 'Zaten indirildi (atlandı)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName otomatik indirme için desteklenmiyor (tarayıcı gerekli)';

  @override
  String get duplicateFileExistsSkipped =>
      'Dosya zaten mevcut olduğu için atlandı';

  @override
  String get notificationDownloadCompleteTitle => 'İndirme Tamamlandı';

  @override
  String get noDownloadLinksAvailable =>
      'Kullanılabilir indirme bağlantısı yok';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'DMCA veya kaldırılma nedeniyle hiçbir otomatik yansıdan indirilemiyor';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Yalnızca oturum açma veya tarayıcı doğrulaması gerektiren yansılar kaldı';

  @override
  String get notificationBatchEndedTitle => 'Toplu İndirme Sonlandı';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Başarılı: $completed · Başarısız/DMCA: $failed · Atlanan: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count tamamlandı ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => '$count atlandı (yinelenen)';

  @override
  String notificationFailedCount(int count) => '$count başarısız/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'İndirmeler Tamamlandı (Kısmen Başarısız)';

  @override
  String get batchPreparing => 'Toplu arama hazırlanıyor';

  @override
  String get batchNoPagesFetched => 'Hiçbir arama sayfası alınamadı.';

  @override
  String get batchWaitingDownloads =>
      'Kuyruktaki indirmelerin tamamlanması bekleniyor';

  @override
  String batchDryRunEstimate(int count) => 'Tahmini $count dosya indirilecek';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Arama durduruldu. $enqueuedCount öğe kuyruğa eklendi';

  @override
  String get batchCompleted => 'Toplu indirme tamamlandı';

  @override
  String get batchCompletedWithPageErrors =>
      'Bazı sayfalar başarısız oldu · Toplu indirme bitti';

  @override
  String batchFailed(Object error) => 'Toplu indirme başarısız: $error';

  @override
  String get batchCancelled => 'Toplu indirme iptal edildi.';

  @override
  String batchCancelFailed(Object error) =>
      'Toplu indirme iptal edilemedi: $error';

  @override
  String batchEndFailed(Object error) =>
      'Toplu indirme sonlandırılamadı: $error';

  @override
  String batchCrawlingPage(int page) => '$page. sayfa aranıyor';

  @override
  String batchPageFailed(int page) => '$page. sayfa alınamadı';

  @override
  String batchPageFailedAbort(int page) =>
      '$page. sayfa alınamadığı için arama durduruldu.';

  @override
  String batchPageNoResults(int page) => '$page. sayfada arama sonucu yok.';

  @override
  String batchPageDone(int page) => '$page. sayfa işlendi';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active etkin/kuyrukta · $paused duraklatıldı';

  @override
  String get batchTaskStreamClosed =>
      'İndirme görev akışı beklenmedik şekilde kapandı.';
}
