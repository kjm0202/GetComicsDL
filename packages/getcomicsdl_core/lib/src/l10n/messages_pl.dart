import 'core_messages.dart';

const CoreMessages coreMessagesPl = _CoreMessagesPl();

String _pluralPl(int count, String one, String few, String many) {
  final n = count.abs();
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (n == 1) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return few;
  }
  return many;
}

final class _CoreMessagesPl extends CoreMessages {
  const _CoreMessagesPl();

  @override
  String get languageCode => 'pl';

  @override
  String get alreadyCompletedSkipped => 'Już pobrano wcześniej (pominięto)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      'Automatyczne pobieranie z $hostDisplayName nie jest obsługiwane (wymaga przeglądarki)';

  @override
  String get duplicateFileExistsSkipped =>
      'Pominięto, ponieważ plik już istnieje';

  @override
  String get notificationDownloadCompleteTitle => 'Pobieranie ukończone';

  @override
  String get noDownloadLinksAvailable => 'Brak dostępnych linków do pobrania';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Nie można pobrać z żadnego automatycznego mirrora z powodu DMCA lub usunięcia pliku';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Pozostały wyłącznie mirrory wymagające logowania lub weryfikacji w przeglądarce';

  @override
  String get notificationBatchEndedTitle => 'Zakończono pobieranie zbiorcze';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Ukończono: $completed · Błędy/DMCA: $failed · Pominięto: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      'Ukończono: $count ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => 'Pominięto (duplikat): $count';

  @override
  String notificationFailedCount(int count) => 'Błędy/DMCA: $count';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Pobieranie ukończone (z błędami)';

  @override
  String get batchPreparing => 'Przygotowywanie wyszukiwania zbiorczego';

  @override
  String get batchNoPagesFetched =>
      'Nie udało się pobrać żadnej strony wyników.';

  @override
  String get batchWaitingDownloads =>
      'Oczekiwanie na zakończenie zadań w kolejce';

  @override
  String batchDryRunEstimate(int count) =>
      'Szacunkowo $count ${_pluralPl(count, 'plik', 'pliki', 'plików')} do pobrania';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Zatrzymano wyszukiwanie. W kolejce: $enqueuedCount';

  @override
  String get batchCompleted => 'Pobieranie zbiorcze ukończone';

  @override
  String get batchCompletedWithPageErrors =>
      'Błąd niektórych stron · Pobieranie zbiorcze zakończone';

  @override
  String batchFailed(Object error) => 'Błąd pobierania zbiorczego: $error';

  @override
  String get batchCancelled => 'Anulowano pobieranie zbiorcze.';

  @override
  String batchCancelFailed(Object error) =>
      'Nie udało się anulować pobierania zbiorczego: $error';

  @override
  String batchEndFailed(Object error) =>
      'Nie udało się zakończyć pobierania zbiorczego: $error';

  @override
  String batchCrawlingPage(int page) => 'Przeszukiwanie strony $page';

  @override
  String batchPageFailed(int page) => 'Nie udało się pobrać strony $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Przerwano wyszukiwanie po błędzie pobierania strony $page.';

  @override
  String batchPageNoResults(int page) =>
      'Brak wyników wyszukiwania na stronie $page.';

  @override
  String batchPageDone(int page) => 'Przetworzono stronę $page';

  @override
  String batchDrainingStatus(int active, int paused) =>
      'Aktywne/w kolejce: $active · Wstrzymane: $paused';

  @override
  String get batchTaskStreamClosed =>
      'Strumień zadań pobierania został nieoczekiwanie zamknięty.';
}
