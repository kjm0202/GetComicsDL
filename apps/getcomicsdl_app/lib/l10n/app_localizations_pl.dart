// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get navSearchQueue => 'Wyszukiwanie i kolejka';

  @override
  String get navSearchQueueShort => 'Szukaj/kolejka';

  @override
  String get navHistory => 'Historia pobierania';

  @override
  String get navHistoryShort => 'Historia';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get sidebarLibrary => 'Biblioteka';

  @override
  String get macosNativeUi => 'Natywny UI macOS';

  @override
  String get searchComicsPlaceholder => 'Szukaj komiksów';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Tytuł lub słowo kluczowe';

  @override
  String get clearSearchTooltip => 'Wyczyść wyszukiwanie';

  @override
  String get searchButton => 'Szukaj';

  @override
  String get initializingMessage =>
      'Inicjowanie magazynu danych i kolejki pobierania...';

  @override
  String initializationError(String error) {
    return 'Błąd inicjalizacji: $error';
  }

  @override
  String get openFolderAction => 'Otwórz folder';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get softwareUpdates => 'Aktualizacje programu';

  @override
  String get autoCheckUpdates => 'Automatycznie sprawdzaj aktualizacje';

  @override
  String get autoDownloadUpdates => 'Automatycznie pobieraj aktualizacje';

  @override
  String get checkUpdatesNow => 'Sprawdź aktualizacje teraz';

  @override
  String get upToDate => 'Używasz najnowszej wersji.';

  @override
  String get updatesUnavailable =>
      'Aktualizacje w aplikacji są dostępne w pakietach wydania.';

  @override
  String get updateSettingsError =>
      'Nie udało się uruchomić aktualizacji. Spróbuj ponownie.';

  @override
  String get installAndRestart => 'Zainstaluj i uruchom ponownie';

  @override
  String get appUpdateFailed =>
      'Aktualizacja nie powiodła się. Sprawdź uprawnienia zapisu do folderu AppImage i spróbuj ponownie.';

  @override
  String get cancel => 'Anuluj';

  @override
  String get close => 'Zamknij';

  @override
  String get delete => 'Usuń';

  @override
  String get refresh => 'Odśwież';

  @override
  String get settingsLanguageSection => 'Język';

  @override
  String get settingsAppLanguageTitle => 'Język aplikacji';

  @override
  String get settingsAppLanguageSubtitle =>
      'Przy pierwszym uruchomieniu używa języka systemu (zastępczo angielski)';

  @override
  String get languageSystem => 'Domyślny systemowy';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Styl interfejsu (natywny motyw systemu)';

  @override
  String get settingsDesktopToolkitTitle => 'Zestaw komponentów UI';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Przełączaj na żywo między stylami macOS (Cupertino Native), Windows (Fluent UI) i Linux (Yaru)';

  @override
  String get settingsStorageSection => 'Ścieżka zapisu i organizacja plików';

  @override
  String get settingsDefaultFolder => 'Domyślny folder pobierania';

  @override
  String get settingsChooseFolder => 'Wybierz folder';

  @override
  String get settingsSelectThisFolder => 'Wybierz ten folder';

  @override
  String get settingsFolderOrganizeRule => 'Reguła porządkowania folderów';

  @override
  String get settingsDuplicatePolicy => 'Obsługa duplikatów plików';

  @override
  String get organizeFlat => 'Pojedynczy folder';

  @override
  String get organizeByQuery => 'Wg zapytania';

  @override
  String get organizeByPost => 'Wg wpisu';

  @override
  String get organizeByQueryAndPost => 'Wg zapytania / wpisu';

  @override
  String get duplicateSkip => 'Pomiń';

  @override
  String get duplicateOverwrite => 'Nadpisz';

  @override
  String get duplicateRename => 'Dodaj numer do nazwy';

  @override
  String get settingsMultiConnSection => 'Szybkie pobieranie wielopołączeniowe';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Jednocześnie pobierane pliki: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Połączenia (wątki) na plik: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Pobiera równolegle w segmentach, gdy serwer obsługuje Range 206 (automatycznie przełącza na jedno połączenie przy HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Minimalny rozmiar pliku do pobierania segmentowego: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Automatycznie wznawiaj przerwane pobierania po uruchomieniu';

  @override
  String get settingsNotificationSection =>
      'Powiadomienia o ukończeniu pobierania';

  @override
  String get settingsNotificationMode => 'Tryb powiadomień';

  @override
  String get notificationBatchSummary => 'Podsumowanie po zakończeniu kolejki';

  @override
  String get notificationPerFile => 'Dla każdego pobranego pliku';

  @override
  String get notificationOff => 'Wyłączone';

  @override
  String get settingsNotifyOnFailure =>
      'Uwzględniaj w powiadomieniach nieudane pobrania / DMCA';

  @override
  String get settingsNotifyOnlyBackground =>
      'Powiadomienia systemowe tylko w tle (baner w aplikacji, gdy aktywna)';

  @override
  String get settingsNotificationSound => 'Odtwarzaj dźwięk powiadomienia';

  @override
  String get settingsSendTestNotification => 'Wyślij powiadomienie testowe';

  @override
  String get testNotificationTitle => 'Powiadomienie testowe GetComicsDL';

  @override
  String get testNotificationBody =>
      'Powiadomienia systemowe o ukończeniu pobierania działają prawidłowo.';

  @override
  String get settingsMirrorPrioritySection =>
      'Priorytet mirrorów (przeciągnij, aby zmienić kolejność)';

  @override
  String get searchFieldPlaceholder =>
      'Wpisz słowa kluczowe (np. Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Szukaj (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Porządkuj: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Porządkuj';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Porządkuj: $mode';
  }

  @override
  String get selectAll => 'Zaznacz wszystko';

  @override
  String get deselectAll => 'Odznacz wszystko';

  @override
  String get selectAllTooltip => 'Zaznacz wszystkie wczytane pozycje';

  @override
  String get deselectAllTooltip => 'Wyczyść zaznaczenie';

  @override
  String resultsCountSummary(int total, int loaded) {
    return 'Wyniki: $loaded z $total';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plików',
      many: 'plików',
      few: 'pliki',
      one: 'plik',
    );
    return 'Pobierz zaznaczone ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Pobierz zaznaczone';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plików',
      many: 'plików',
      few: 'pliki',
      one: 'plik',
    );
    return 'Pobierz zaznaczone ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Pobierz zbiorczo';

  @override
  String get batchRunning => 'Pobieranie w toku';

  @override
  String get batchDownloadTooltip =>
      'Automatycznie pobierz zbiorczo wszystkie strony dla bieżącego zapytania';

  @override
  String get enqueuedBannerTitle => 'Dodano do kolejki pobierania';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plików',
      many: 'plików',
      few: 'pliki',
      one: 'plik',
    );
    return 'Dodano $count $_temp0 do kolejki pobierania.';
  }

  @override
  String get batchErrorBannerTitle => 'Błąd pobierania zbiorczego';

  @override
  String get emptySearchHintToolbar =>
      'Wpisz słowa kluczowe w pasku wyszukiwania (⌘F), aby znaleźć komiksy.';

  @override
  String get emptySearchHintDefault =>
      'Wpisz słowa kluczowe w powyższym polu, aby znaleźć komiksy.';

  @override
  String noSearchResults(String query) {
    return 'Brak wyników wyszukiwania dla „$query”.';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Wczytaj więcej (strona $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Wystąpił błąd podczas wyszukiwania: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Nie udało się wczytać kolejnych stron: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaznaczono $count plików',
      many: 'Zaznaczono $count plików',
      few: 'Zaznaczono $count pliki',
      one: 'Zaznaczono $count plik',
    );
    return '$_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Wyszukiwanie...';

  @override
  String get openPostInBrowserTooltip => 'Otwórz wpis w przeglądarce';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plików',
      many: 'plików',
      few: 'pliki',
      one: 'plik',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Pobrano';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Częściowo ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Brak auto-mirrorów (przeglądarka/logowanie)';

  @override
  String get collapseFilesTooltip => 'Zwiń listę plików';

  @override
  String get expandFilesTooltip => 'Rozwiń, aby wybrać pojedyncze pliki';

  @override
  String get itemCompletedBadge => 'Ukończono';

  @override
  String downloadQueueTitle(int count) {
    return 'Kolejka pobierania ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Ponów wszystkie nieudane ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Ponawianie nieudanych';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementów',
      many: 'elementów',
      few: 'elementy',
      one: 'element',
    );
    return 'Ponownie dodano $count $_temp0 do kolejki.';
  }

  @override
  String get pauseAllTooltip => 'Wstrzymaj wszystkie';

  @override
  String get resumeAllTooltip => 'Wznów wszystkie';

  @override
  String get cancelAllActiveTooltip => 'Anuluj wszystkie aktywne i oczekujące';

  @override
  String get cancelAllDialogTitle => 'Anuluj całą kolejkę pobierania';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktywnych lub oczekujących elementów',
      many: '$count aktywnych lub oczekujących elementów',
      few: '$count aktywne lub oczekujące elementy',
      one: '$count aktywny lub oczekujący element',
    );
    return 'Anulować $_temp0?';
  }

  @override
  String get cancelAllConfirm => 'Anuluj wszystkie';

  @override
  String get clearCompletedTooltip =>
      'Wyczyść ukończone, pominięte i anulowane';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Przetworzono $done / $total';
  }

  @override
  String get filterAll => 'Wszystkie';

  @override
  String filterActive(int count) {
    return 'Aktywne ($count)';
  }

  @override
  String get filterQueuedPaused => 'W kolejce/Wstrzymane';

  @override
  String get filterCompleted => 'Ukończone';

  @override
  String filterFailed(int count) {
    return 'Błędy/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Brak pobrań w tym stanie.';

  @override
  String get pauseAction => 'Wstrzymaj';

  @override
  String get resumeAction => 'Wznów';

  @override
  String get cancelAction => 'Anuluj';

  @override
  String get failureDetailsAction => 'Szczegóły błędu';

  @override
  String get browserAction => 'Przeglądarka';

  @override
  String get retryAction => 'Ponów';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Próby mirrorów — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Otwórz wpis w przeglądarce';

  @override
  String etaSeconds(int seconds) {
    return 'pozostało $seconds s';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return 'pozostało $minutes min $seconds s';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return 'pozostało $hours godz. $minutes min';
  }

  @override
  String get statusQueued => 'W kolejce';

  @override
  String statusResolving(String host) {
    return 'Sprawdzanie ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Pobieranie';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    String _temp0 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: 'wątków',
      many: 'wątków',
      few: 'wątki',
      one: 'wątek',
    );
    return '$host · $threads $_temp0';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 1 połączenie';
  }

  @override
  String statusCompleted(String host) {
    return 'Ukończono ($host)';
  }

  @override
  String get statusPaused => 'Wstrzymano';

  @override
  String get statusSkippedDuplicate => 'Pominięto (duplikat)';

  @override
  String get statusFailedDmca => 'DMCA / Usunięto';

  @override
  String get statusFailedBrowserRequired => 'Wymaga przeglądarki';

  @override
  String get statusFailedRetryable => 'Błąd (można ponowić)';

  @override
  String get statusCancelled => 'Anulowano';

  @override
  String get historySearchPlaceholder => 'Szukaj w historii pobierania...';

  @override
  String historyTotalCount(int count) {
    return 'Łącznie: $count';
  }

  @override
  String get clearHistory => 'Wyczyść historię';

  @override
  String get clearHistoryTooltip => 'Wyczyść całą historię';

  @override
  String get clearHistoryDialogTitle => 'Wyczyść całą historię';

  @override
  String get clearHistoryDialogMessage =>
      'Wyczyścić wszystkie wpisy ukończonych pobrań? (Pobrane pliki na dysku nie zostaną usunięte)';

  @override
  String get emptyHistory => 'Brak ukończonych pobrań w historii.';

  @override
  String get fileExistsBadge => 'Plik istnieje';

  @override
  String get fileMovedOrDeletedBadge => 'Przeniesiono/usunięto';

  @override
  String get deleteHistoryTooltip => 'Usuń wpis';

  @override
  String get batchDialogTitle => 'Pobieranie zbiorcze';

  @override
  String batchDialogQuery(String query) {
    return 'Zapytanie: „$query”';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'pozycji',
      many: 'pozycji',
      few: 'pozycje',
      one: 'pozycja',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'stron',
      many: 'stron',
      few: 'strony',
      one: 'strona',
    );
    return 'Szacowane wyniki: ~$items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Strona początkowa';

  @override
  String get batchMaxPages => 'Maks. liczba stron';

  @override
  String get batchMaxPagesHint => 'Wszystkie';

  @override
  String get batchMaxPosts => 'Maks. liczba wpisów';

  @override
  String get batchMaxPostsHint => 'Bez limitu';

  @override
  String get batchPerPage => 'Na stronę (1–100)';

  @override
  String get batchPageDelayMs => 'Opóźnienie między stronami (ms)';

  @override
  String get batchOrganizeMode => 'Porządkowanie folderów';

  @override
  String get batchSkipCompleted => 'Pomiń już pobrane pozycje';

  @override
  String get batchSkipUnsupported =>
      'Pomiń pozycje tylko z nieobsługiwanymi mirrorami';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Zapisz w: $dir · Obsługa duplikatów: $policy';
  }

  @override
  String get batchStartButton => 'Rozpocznij pobieranie zbiorcze';

  @override
  String get batchEmptyQueryError => 'Zapytanie jest puste.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: wpisz liczbę całkowitą ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: wpisz liczbę całkowitą od $min do $max.';
  }

  @override
  String get batchPhaseIdle => 'Bezczynne';

  @override
  String get batchPhaseCrawling => 'Zbieranie wyników';

  @override
  String get batchPhaseDraining => 'Pobieranie';

  @override
  String get batchPhaseCompleted => 'Ukończono';

  @override
  String get batchPhaseCancelled => 'Anulowano';

  @override
  String get batchPhaseFailed => 'Błąd';

  @override
  String batchBannerTitle(String query) {
    return 'Pobieranie zbiorcze: „$query”';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Błędy stron ($count)';
  }

  @override
  String get batchStopCrawling => 'Zatrzymaj zbieranie';

  @override
  String get batchCancelButton => 'Anuluj całość';

  @override
  String get batchCancelDialogTitle => 'Anuluj pobieranie zbiorcze';

  @override
  String get batchCancelDialogMessage =>
      'Zatrzymać zbieranie wyników wyszukiwania i anulować wszystkie pozostałe pobrania w tej sesji zbiorczej?';

  @override
  String get batchCancelConfirm => 'Anuluj całość';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      posts,
      locale: localeName,
      other: 'wpisów',
      many: 'wpisów',
      few: 'wpisy',
      one: 'wpis',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'plików',
      many: 'plików',
      few: 'pliki',
      one: 'plik',
    );
    return 'Strony $fetched/$total · Znaleziono $posts $_temp0 / $files $_temp1 · Dodano do kolejki: $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Ukończono: $completed · Aktywne/w kolejce: $active · Pominięto: $skipped · Błędy: $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Anulowano: $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Błędy pobierania stron ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Strona $page';
  }
}
