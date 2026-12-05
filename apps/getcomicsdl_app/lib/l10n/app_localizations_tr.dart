// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navSearchQueue => 'Arama ve Kuyruk';

  @override
  String get navSearchQueueShort => 'Arama/Kuyruk';

  @override
  String get navHistory => 'İndirme Geçmişi';

  @override
  String get navHistoryShort => 'Geçmiş';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get sidebarLibrary => 'Kitaplık';

  @override
  String get macosNativeUi => 'macOS Yerel Arayüzü';

  @override
  String get searchComicsPlaceholder => 'Çizgi roman ara';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Başlık veya anahtar sözcük';

  @override
  String get clearSearchTooltip => 'Aramayı temizle';

  @override
  String get searchButton => 'Ara';

  @override
  String get initializingMessage =>
      'Depolama ve indirme kuyruğu başlatılıyor...';

  @override
  String initializationError(String error) {
    return 'Başlatma hatası: $error';
  }

  @override
  String get openFolderAction => 'Klasörü Aç';

  @override
  String get confirm => 'Onayla';

  @override
  String get softwareUpdates => 'Yazılım güncellemeleri';

  @override
  String get autoCheckUpdates => 'Güncellemeleri otomatik denetle';

  @override
  String get autoDownloadUpdates => 'Güncellemeleri otomatik indir';

  @override
  String get checkUpdatesNow => 'Güncellemeleri şimdi denetle';

  @override
  String get upToDate => 'En son sürümü kullanıyorsunuz.';

  @override
  String get updatesUnavailable =>
      'Uygulama içi güncellemeler yayımlanan paketlerde kullanılabilir.';

  @override
  String get updateSettingsError =>
      'Güncelleyiciye erişilemedi. Tekrar deneyin.';

  @override
  String get installAndRestart => 'Yükle ve yeniden başlat';

  @override
  String get appUpdateFailed =>
      'Güncelleme başarısız. AppImage klasörüne yazma izniniz olduğunu kontrol edip tekrar deneyin.';

  @override
  String get cancel => 'İptal';

  @override
  String get close => 'Kapat';

  @override
  String get delete => 'Sil';

  @override
  String get refresh => 'Yenile';

  @override
  String get settingsLanguageSection => 'Dil';

  @override
  String get settingsAppLanguageTitle => 'Uygulama Dili';

  @override
  String get settingsAppLanguageSubtitle =>
      'İlk açılışta işletim sistemi dilini kullanır (desteklenmiyorsa İngilizceye döner)';

  @override
  String get languageSystem => 'Sistem Varsayılanı';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => 'Arayüz Stili (Platform Yerel Teması)';

  @override
  String get settingsDesktopToolkitTitle => 'Masaüstü Arayüz Araç Takımı';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'macOS (Cupertino Native), Windows (Fluent UI) ve Linux (Yaru) stilleri arasında anlık geçiş yapın';

  @override
  String get settingsStorageSection => 'Depolama Yolu ve Dosya Düzenleme';

  @override
  String get settingsDefaultFolder => 'Varsayılan İndirme Klasörü';

  @override
  String get settingsChooseFolder => 'Klasör Seç';

  @override
  String get settingsSelectThisFolder => 'Bu Klasörü Seç';

  @override
  String get settingsFolderOrganizeRule => 'Klasör Düzenleme Kuralı';

  @override
  String get settingsDuplicatePolicy => 'Yinelenen Dosya Politikası';

  @override
  String get organizeFlat => 'Tek Klasör';

  @override
  String get organizeByQuery => 'Arama Sorgusuna Göre';

  @override
  String get organizeByPost => 'Gönderiye Göre';

  @override
  String get organizeByQueryAndPost => 'Sorgu / Gönderiye Göre';

  @override
  String get duplicateSkip => 'Atla';

  @override
  String get duplicateOverwrite => 'Üzerine Yaz';

  @override
  String get duplicateRename => 'Numara ile Yeniden Adlandır';

  @override
  String get settingsMultiConnSection =>
      'Yüksek Hızlı Çoklu Bağlantılı İndirmeler';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Eş zamanlı dosya indirme sayısı: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Dosya başına bağlantı (iş parçacığı): $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Sunucu Range 206 desteklediğinde paralel parçalar halinde indirir (HTTP 429 durumunda otomatik olarak tek bağlantıya döner)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Parçalı indirme için minimum dosya boyutu: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Başlangıçta yarıda kalan indirmeleri otomatik olarak sürdür';

  @override
  String get settingsNotificationSection => 'İndirme Tamamlama Bildirimleri';

  @override
  String get settingsNotificationMode => 'Bildirim Modu';

  @override
  String get notificationBatchSummary => 'Kuyruk tamamlandığında özet';

  @override
  String get notificationPerFile => 'Tamamlanan her dosya için';

  @override
  String get notificationOff => 'Kapalı';

  @override
  String get settingsNotifyOnFailure =>
      'Başarısız/DMCA öğelerini bildirimlere dahil et';

  @override
  String get settingsNotifyOnlyBackground =>
      'Sistem bildirimi yalnızca arka plandayken (odaktayken uygulama içi uyarı)';

  @override
  String get settingsNotificationSound => 'Bildirim sesi çal';

  @override
  String get settingsSendTestNotification => 'Test Bildirimi Gönder';

  @override
  String get testNotificationTitle => 'GetComicsDL Test Bildirimi';

  @override
  String get testNotificationBody =>
      'İndirme tamamlama sistem bildirimleri düzgün çalışıyor.';

  @override
  String get settingsMirrorPrioritySection =>
      'Yansı Önceliği (Sıralamak için Sürükleyin)';

  @override
  String get searchFieldPlaceholder =>
      'Anahtar sözcük ara (ör. Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Anahtar sözcük ara (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Klasör Düzeni: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Klasör Düzeni';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Klasör düzeni: $mode';
  }

  @override
  String get selectAll => 'Tümünü Seç';

  @override
  String get deselectAll => 'Seçimi Kaldır';

  @override
  String get selectAllTooltip => 'Yüklenen tüm öğeleri seç';

  @override
  String get deselectAllTooltip => 'Tüm seçimleri temizle';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded / $total sonuç';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosya',
      one: 'dosya',
    );
    return 'Seçilenleri İndir ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Seçilenleri İndir';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosya',
      one: 'dosya',
    );
    return 'Seçilenleri indir ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Toplu İndirme';

  @override
  String get batchRunning => 'Toplu İndiriliyor';

  @override
  String get batchDownloadTooltip =>
      'Geçerli arama sorgusunun tüm sayfalarını otomatik olarak toplu indir';

  @override
  String get enqueuedBannerTitle => 'İndirme Kuyruğuna Eklendi';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosya',
      one: 'dosya',
    );
    return '$count $_temp0 indirme kuyruğuna eklendi.';
  }

  @override
  String get batchErrorBannerTitle => 'Toplu İndirme Hatası';

  @override
  String get emptySearchHintToolbar =>
      'Çizgi roman bulmak için araç çubuğundaki arama alanına (⌘F) anahtar sözcük girin.';

  @override
  String get emptySearchHintDefault =>
      'Çizgi roman bulmak için yukarıdaki arama çubuğuna anahtar sözcük girin.';

  @override
  String noSearchResults(String query) {
    return '\"$query\" için arama sonucu bulunamadı.';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Daha Fazla Yükle (Sayfa $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Arama sırasında bir hata oluştu: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Daha fazla sayfa yüklenemedi: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosya',
      one: 'dosya',
    );
    return '$count $_temp0 seçildi · $organizeMode';
  }

  @override
  String get searchingStatus => 'Aranıyor...';

  @override
  String get openPostInBrowserTooltip => 'Gönderiyi tarayıcıda aç';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dosya',
      one: 'dosya',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'İndirildi';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Kısmi ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Otomatik yansı yok (tarayıcı/giriş gerekli)';

  @override
  String get collapseFilesTooltip => 'Dosya listesini daralt';

  @override
  String get expandFilesTooltip => 'Tek tek dosya seçmek için genişlet';

  @override
  String get itemCompletedBadge => 'Tamamlandı';

  @override
  String downloadQueueTitle(int count) {
    return 'İndirme Kuyruğu ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Tüm başarısız öğeleri yeniden dene ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Başarısız Öğeler Yeniden Deneniyor';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'öğe',
      one: 'öğe',
    );
    return '$count $_temp0 yeniden kuyruğa eklendi.';
  }

  @override
  String get pauseAllTooltip => 'Tümünü duraklat';

  @override
  String get resumeAllTooltip => 'Tümünü sürdür';

  @override
  String get cancelAllActiveTooltip => 'Etkin/kuyruktaki tüm öğeleri iptal et';

  @override
  String get cancelAllDialogTitle => 'Tüm İndirme Kuyruğunu İptal Et';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Etkin veya kuyruktaki $count öğenin tümü iptal edilsin mi?',
      one: 'Etkin veya kuyruktaki $count öğe iptal edilsin mi?',
    );
    return '$_temp0';
  }

  @override
  String get cancelAllConfirm => 'Tümünü İptal Et';

  @override
  String get clearCompletedTooltip =>
      'Tamamlanan/atlanan/iptal edilenleri temizle';

  @override
  String queueProgressSummary(int done, int total) {
    return 'İşlenen $done / $total';
  }

  @override
  String get filterAll => 'Tümü';

  @override
  String filterActive(int count) {
    return 'Etkin ($count)';
  }

  @override
  String get filterQueuedPaused => 'Kuyrukta/Duraklatıldı';

  @override
  String get filterCompleted => 'Tamamlandı';

  @override
  String filterFailed(int count) {
    return 'Başarısız/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Bu durum için indirme yok.';

  @override
  String get pauseAction => 'Duraklat';

  @override
  String get resumeAction => 'Sürdür';

  @override
  String get cancelAction => 'İptal Et';

  @override
  String get failureDetailsAction => 'Hata Ayrıntıları';

  @override
  String get browserAction => 'Tarayıcı';

  @override
  String get retryAction => 'Yeniden Dene';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Yansı Denemeleri — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Gönderiyi Tarayıcıda Aç';

  @override
  String etaSeconds(int seconds) {
    return '$seconds sn kaldı';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '$minutes dk $seconds sn kaldı';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '$hours sa $minutes dk kaldı';
  }

  @override
  String get statusQueued => 'Kuyrukta';

  @override
  String statusResolving(String host) {
    return 'Çözümleniyor ($host)';
  }

  @override
  String get statusDownloadingFallback => 'İndiriliyor';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads iş parçacığı';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Tekli';
  }

  @override
  String statusCompleted(String host) {
    return 'Tamamlandı ($host)';
  }

  @override
  String get statusPaused => 'Duraklatıldı';

  @override
  String get statusSkippedDuplicate => 'Atlandı (Yinelenen)';

  @override
  String get statusFailedDmca => 'DMCA / Kaldırıldı';

  @override
  String get statusFailedBrowserRequired => 'Tarayıcı Doğrulaması Gerekli';

  @override
  String get statusFailedRetryable => 'Başarısız (Yeniden Denenebilir)';

  @override
  String get statusCancelled => 'İptal Edildi';

  @override
  String get historySearchPlaceholder => 'İndirme geçmişinde ara...';

  @override
  String historyTotalCount(int count) {
    return 'Toplam $count';
  }

  @override
  String get clearHistory => 'Geçmişi Temizle';

  @override
  String get clearHistoryTooltip => 'Tüm geçmişi temizle';

  @override
  String get clearHistoryDialogTitle => 'Tüm Geçmişi Temizle';

  @override
  String get clearHistoryDialogMessage =>
      'Tamamlanan tüm indirme geçmişi kayıtları temizlensin mi? (Diske indirilen dosyalar silinmez)';

  @override
  String get emptyHistory => 'Henüz tamamlanmış indirme geçmişi yok.';

  @override
  String get fileExistsBadge => 'Dosya Mevcut';

  @override
  String get fileMovedOrDeletedBadge => 'Taşındı/Silindi';

  @override
  String get deleteHistoryTooltip => 'Kaydı Sil';

  @override
  String get batchDialogTitle => 'Toplu İndirme';

  @override
  String batchDialogQuery(String query) {
    return 'Sorgu: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    return 'Tahmini sonuç: ~$items öğe · $pages sayfa';
  }

  @override
  String get batchStartPage => 'Başlangıç Sayfası';

  @override
  String get batchMaxPages => 'En Fazla Sayfa';

  @override
  String get batchMaxPagesHint => 'Tümü';

  @override
  String get batchMaxPosts => 'En Fazla Gönderi';

  @override
  String get batchMaxPostsHint => 'Sınırsız';

  @override
  String get batchPerPage => 'Sayfa Başına (1–100)';

  @override
  String get batchPageDelayMs => 'Sayfa İsteği Gecikmesi (ms)';

  @override
  String get batchOrganizeMode => 'Klasör Düzeni';

  @override
  String get batchSkipCompleted => 'Zaten tamamlanan öğeleri atla';

  @override
  String get batchSkipUnsupported =>
      'Yalnızca desteklenmeyen yansılara sahip öğeleri atla';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Kayıt konumu: $dir · Yinelenen dosya politikası: $policy';
  }

  @override
  String get batchStartButton => 'Toplu İndirmeyi Başlat';

  @override
  String get batchEmptyQueryError => 'Arama sorgusu boş.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: $min veya daha büyük bir tam sayı girin.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: $min ile $max arasında bir tam sayı girin.';
  }

  @override
  String get batchPhaseIdle => 'Boşta';

  @override
  String get batchPhaseCrawling => 'Arama sonuçları toplanıyor';

  @override
  String get batchPhaseDraining => 'Toplu indiriliyor';

  @override
  String get batchPhaseCompleted => 'Toplu İndirme Tamamlandı';

  @override
  String get batchPhaseCancelled => 'Toplu İndirme İptal Edildi';

  @override
  String get batchPhaseFailed => 'Toplu İndirme Hatası';

  @override
  String batchBannerTitle(String query) {
    return 'Toplu: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Sayfa Hataları ($count)';
  }

  @override
  String get batchStopCrawling => 'Toplamayı Durdur';

  @override
  String get batchCancelButton => 'İndirmeyi İptal Et';

  @override
  String get batchCancelDialogTitle => 'Toplu İndirmeyi İptal Et';

  @override
  String get batchCancelDialogMessage =>
      'Arama sonuçlarının toplanması durdurulup bu toplu indirmedeki kalan tüm indirmeler iptal edilsin mi?';

  @override
  String get batchCancelConfirm => 'Evet, İptal Et';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return 'Sayfa $fetched/$total · $posts gönderi / $files dosya bulundu · Kuyruğa eklenen $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Tamamlanan $completed · Etkin/Kuyrukta $active · Atlanan $skipped · Başarısız $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · İptal edilen $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Toplu İndirme Sayfa Hataları ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Sayfa $page';
  }
}
