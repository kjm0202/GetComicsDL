import 'core_messages.dart';

const CoreMessages coreMessagesDe = _CoreMessagesDe();

final class _CoreMessagesDe extends CoreMessages {
  const _CoreMessagesDe();

  @override
  String get languageCode => 'de';

  @override
  String get alreadyCompletedSkipped =>
      'Bereits heruntergeladen (übersprungen)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName unterstützt keinen automatischen Download (Browser erforderlich)';

  @override
  String get duplicateFileExistsSkipped =>
      'Übersprungen, da die Datei bereits existiert';

  @override
  String get notificationDownloadCompleteTitle => 'Download abgeschlossen';

  @override
  String get noDownloadLinksAvailable => 'Keine Download-Links verfügbar';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Download über keinen automatischen Mirror möglich (DMCA oder entfernt)';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Es verbleiben nur Mirrors, die eine Anmeldung oder Browser-Verifizierung erfordern';

  @override
  String get notificationBatchEndedTitle => 'Batch-Download beendet';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Erfolgreich: $completed · Fehler/DMCA: $failed · Übersprungen: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count abgeschlossen ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) =>
      '$count übersprungen (Duplikat)';

  @override
  String notificationFailedCount(int count) => '$count Fehler/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Downloads abgeschlossen (mit Fehlern)';

  @override
  String get batchPreparing => 'Batch-Suche wird vorbereitet';

  @override
  String get batchNoPagesFetched =>
      'Es konnten keine Suchseiten abgerufen werden.';

  @override
  String get batchWaitingDownloads =>
      'Warten auf Abschluss der eingereihten Downloads';

  @override
  String batchDryRunEstimate(int count) =>
      'Voraussichtlich $count ${count == 1 ? 'Datei' : 'Dateien'} zum Herunterladen';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Suche gestoppt. $enqueuedCount eingereiht';

  @override
  String get batchCompleted => 'Batch abgeschlossen';

  @override
  String get batchCompletedWithPageErrors =>
      'Einige Seiten fehlgeschlagen · Batch beendet';

  @override
  String batchFailed(Object error) => 'Batch fehlgeschlagen: $error';

  @override
  String get batchCancelled => 'Batch-Download abgebrochen.';

  @override
  String batchCancelFailed(Object error) =>
      'Batch konnte nicht abgebrochen werden: $error';

  @override
  String batchEndFailed(Object error) =>
      'Batch konnte nicht abgeschlossen werden: $error';

  @override
  String batchCrawlingPage(int page) => 'Seite $page wird durchsucht';

  @override
  String batchPageFailed(int page) =>
      'Seite $page konnte nicht abgerufen werden';

  @override
  String batchPageFailedAbort(int page) =>
      'Suche nach Fehler beim Abrufen von Seite $page abgebrochen.';

  @override
  String batchPageNoResults(int page) =>
      'Keine Suchergebnisse auf Seite $page.';

  @override
  String batchPageDone(int page) => 'Seite $page verarbeitet';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active aktiv/wartend · $paused pausiert';

  @override
  String get batchTaskStreamClosed =>
      'Der Stream der Download-Aufgaben wurde unerwartet geschlossen.';
}
