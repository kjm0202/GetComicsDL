import 'core_messages.dart';

const CoreMessages coreMessagesIt = _CoreMessagesIt();

final class _CoreMessagesIt extends CoreMessages {
  const _CoreMessagesIt();

  @override
  String get languageCode => 'it';

  @override
  String get alreadyCompletedSkipped => 'Già scaricato (saltato)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName non è supportato per il download automatico (richiede browser)';

  @override
  String get duplicateFileExistsSkipped =>
      'Saltato perché il file esiste già';

  @override
  String get notificationDownloadCompleteTitle => 'Download completato';

  @override
  String get noDownloadLinksAvailable =>
      'Nessun link di download disponibile';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Impossibile scaricare da alcun mirror automatico a causa di DMCA o rimozione';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Rimangono solo mirror che richiedono accesso o verifica tramite browser';

  @override
  String get notificationBatchEndedTitle => 'Download batch terminato';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Riusciti: $completed · Non riusciti/DMCA: $failed · Saltati: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count ${count == 1 ? 'completato' : 'completati'} ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) =>
      '$count ${count == 1 ? 'saltato (duplicato)' : 'saltati (duplicati)'}';

  @override
  String notificationFailedCount(int count) =>
      '$count ${count == 1 ? 'non riuscito' : 'non riusciti'}/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Download completati (con errori)';

  @override
  String get batchPreparing => 'Preparazione ricerca batch';

  @override
  String get batchNoPagesFetched =>
      'Impossibile recuperare alcuna pagina di ricerca.';

  @override
  String get batchWaitingDownloads =>
      'In attesa del completamento dei download in coda';

  @override
  String batchDryRunEstimate(int count) =>
      '${count == 1 ? 'Stimato 1 file' : 'Stimati $count file'} da scaricare';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Ricerca interrotta. $enqueuedCount in coda';

  @override
  String get batchCompleted => 'Batch completato';

  @override
  String get batchCompletedWithPageErrors =>
      'Errori su alcune pagine · Batch terminato';

  @override
  String batchFailed(Object error) => 'Batch non riuscito: $error';

  @override
  String get batchCancelled => 'Download batch annullato.';

  @override
  String batchCancelFailed(Object error) =>
      'Impossibile annullare il batch: $error';

  @override
  String batchEndFailed(Object error) =>
      'Impossibile finalizzare il batch: $error';

  @override
  String batchCrawlingPage(int page) => 'Ricerca pagina $page';

  @override
  String batchPageFailed(int page) => 'Recupero pagina $page non riuscito';

  @override
  String batchPageFailedAbort(int page) =>
      'Ricerca interrotta dopo il mancato recupero della pagina $page.';

  @override
  String batchPageNoResults(int page) =>
      'Nessun risultato di ricerca a pagina $page.';

  @override
  String batchPageDone(int page) => 'Pagina $page elaborata';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active ${active == 1 ? 'attivo' : 'attivi'}/in coda · $paused in pausa';

  @override
  String get batchTaskStreamClosed =>
      'Il flusso delle attività di download si è chiuso in modo imprevisto.';
}
