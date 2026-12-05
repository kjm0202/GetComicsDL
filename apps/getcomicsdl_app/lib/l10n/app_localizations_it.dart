// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get navSearchQueue => 'Ricerca e coda';

  @override
  String get navSearchQueueShort => 'Ricerca/Coda';

  @override
  String get navHistory => 'Cronologia download';

  @override
  String get navHistoryShort => 'Cronologia';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get sidebarLibrary => 'Libreria';

  @override
  String get macosNativeUi => 'UI nativa macOS';

  @override
  String get searchComicsPlaceholder => 'Cerca fumetti';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Titolo o parola chiave';

  @override
  String get clearSearchTooltip => 'Cancella ricerca';

  @override
  String get searchButton => 'Cerca';

  @override
  String get initializingMessage =>
      'Inizializzazione dell\'archivio e della coda di download...';

  @override
  String initializationError(String error) {
    return 'Errore di inizializzazione: $error';
  }

  @override
  String get openFolderAction => 'Apri cartella';

  @override
  String get confirm => 'Conferma';

  @override
  String get softwareUpdates => 'Aggiornamenti software';

  @override
  String get autoCheckUpdates => 'Cerca aggiornamenti automaticamente';

  @override
  String get autoDownloadUpdates => 'Scarica aggiornamenti automaticamente';

  @override
  String get checkUpdatesNow => 'Cerca aggiornamenti ora';

  @override
  String get upToDate => 'La versione è aggiornata.';

  @override
  String get updatesUnavailable =>
      'Gli aggiornamenti in-app sono disponibili nei pacchetti di rilascio.';

  @override
  String get updateSettingsError =>
      'Impossibile accedere al servizio di aggiornamento. Riprova.';

  @override
  String get installAndRestart => 'Installa e riavvia';

  @override
  String get appUpdateFailed =>
      'Aggiornamento non riuscito. Verifica i permessi di scrittura della cartella AppImage e riprova.';

  @override
  String get cancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get delete => 'Elimina';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get settingsLanguageSection => 'Lingua';

  @override
  String get settingsAppLanguageTitle => 'Lingua dell\'app';

  @override
  String get settingsAppLanguageSubtitle =>
      'Segue la lingua del sistema operativo al primo avvio (altrimenti usa l\'inglese)';

  @override
  String get languageSystem => 'Predefinita di sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Stile UI (tema nativo della piattaforma)';

  @override
  String get settingsDesktopToolkitTitle => 'Toolkit UI desktop';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Passa in tempo reale tra gli stili macOS (Cupertino Native), Windows (Fluent UI) e Linux (Yaru)';

  @override
  String get settingsStorageSection =>
      'Percorso di salvataggio e organizzazione file';

  @override
  String get settingsDefaultFolder => 'Cartella di download predefinita';

  @override
  String get settingsChooseFolder => 'Scegli cartella';

  @override
  String get settingsSelectThisFolder => 'Seleziona questa cartella';

  @override
  String get settingsFolderOrganizeRule => 'Regola di organizzazione cartelle';

  @override
  String get settingsDuplicatePolicy => 'Gestione file duplicati';

  @override
  String get organizeFlat => 'Cartella singola';

  @override
  String get organizeByQuery => 'Per ricerca';

  @override
  String get organizeByPost => 'Per post';

  @override
  String get organizeByQueryAndPost => 'Per ricerca / post';

  @override
  String get duplicateSkip => 'Salta';

  @override
  String get duplicateOverwrite => 'Sovrascrivi';

  @override
  String get duplicateRename => 'Rinomina con numero';

  @override
  String get settingsMultiConnSection =>
      'Download multiconnessione ad alta velocità';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Download simultanei di file: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Connessioni (thread) per file: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Scarica in segmenti paralleli quando il server supporta Range 206 (torna automaticamente alla connessione singola in caso di HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Dimensione minima del file per il download segmentato: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Riprendi automaticamente i download interrotti all\'avvio';

  @override
  String get settingsNotificationSection =>
      'Notifiche di completamento download';

  @override
  String get settingsNotificationMode => 'Modalità di notifica';

  @override
  String get notificationBatchSummary => 'Riepilogo al termine della coda';

  @override
  String get notificationPerFile => 'Per ogni file completato';

  @override
  String get notificationOff => 'Disattivate';

  @override
  String get settingsNotifyOnFailure =>
      'Includi elementi non riusciti/DMCA nelle notifiche';

  @override
  String get settingsNotifyOnlyBackground =>
      'Notifica di sistema solo in background (banner in-app se in primo piano)';

  @override
  String get settingsNotificationSound => 'Riproduci suono di notifica';

  @override
  String get settingsSendTestNotification => 'Invia notifica di prova';

  @override
  String get testNotificationTitle => 'Notifica di prova GetComicsDL';

  @override
  String get testNotificationBody =>
      'Le notifiche di sistema per il completamento dei download funzionano correttamente.';

  @override
  String get settingsMirrorPrioritySection =>
      'Priorità mirror (trascina per riordinare)';

  @override
  String get searchFieldPlaceholder =>
      'Cerca parole chiave (es. Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder =>
      'Cerca parole chiave (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Organizza: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Organizza';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Organizza: $mode';
  }

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get deselectAll => 'Deseleziona tutto';

  @override
  String get selectAllTooltip => 'Seleziona tutti gli elementi caricati';

  @override
  String get deselectAllTooltip => 'Rimuovi tutte le selezioni';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded di $total risultati';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'file',
      one: 'file',
    );
    return 'Scarica selezionati ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Scarica selezionati';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'file',
      one: 'file',
    );
    return 'Scarica selezionati ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Download batch';

  @override
  String get batchRunning => 'Batch in corso';

  @override
  String get batchDownloadTooltip =>
      'Scarica automaticamente in blocco tutte le pagine per la ricerca corrente';

  @override
  String get enqueuedBannerTitle => 'Aggiunto alla coda di download';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'file aggiunti',
      one: 'file aggiunto',
    );
    return '$count $_temp0 alla coda di download.';
  }

  @override
  String get batchErrorBannerTitle => 'Errore download batch';

  @override
  String get emptySearchHintToolbar =>
      'Inserisci parole chiave nel campo di ricerca della barra degli strumenti (⌘F) per cercare fumetti.';

  @override
  String get emptySearchHintDefault =>
      'Inserisci parole chiave nella barra di ricerca in alto per cercare fumetti.';

  @override
  String noSearchResults(String query) {
    return 'Nessun risultato trovato per \"$query\".';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Carica altri (Pagina $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Si è verificato un errore durante la ricerca: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Impossibile caricare altre pagine: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'file selezionati',
      one: 'file selezionato',
    );
    return '$count $_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Ricerca in corso...';

  @override
  String get openPostInBrowserTooltip => 'Apri post nel browser';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'file',
      one: 'file',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Scaricato';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Parziale ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Nessun mirror automatico (richiede browser/accesso)';

  @override
  String get collapseFilesTooltip => 'Comprimi elenco file';

  @override
  String get expandFilesTooltip => 'Espandi per selezionare i singoli file';

  @override
  String get itemCompletedBadge => 'Completato';

  @override
  String downloadQueueTitle(int count) {
    return 'Coda di download ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Riprova tutti gli elementi non riusciti ($count)';
  }

  @override
  String get retryAllFailedBannerTitle =>
      'Nuovo tentativo per elementi non riusciti';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementi rimessi',
      one: 'elemento rimesso',
    );
    return '$count $_temp0 in coda.';
  }

  @override
  String get pauseAllTooltip => 'Metti tutto in pausa';

  @override
  String get resumeAllTooltip => 'Riprendi tutto';

  @override
  String get cancelAllActiveTooltip =>
      'Annulla tutti gli elementi attivi/in coda';

  @override
  String get cancelAllDialogTitle => 'Annulla l\'intera coda di download';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementi attivi o in coda',
      one: 'elemento attivo o in coda',
    );
    return 'Annullare $count $_temp0?';
  }

  @override
  String get cancelAllConfirm => 'Annulla tutto';

  @override
  String get clearCompletedTooltip => 'Rimuovi completati/saltati/annullati';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Elaborati $done / $total';
  }

  @override
  String get filterAll => 'Tutti';

  @override
  String filterActive(int count) {
    return 'Attivi ($count)';
  }

  @override
  String get filterQueuedPaused => 'In coda/In pausa';

  @override
  String get filterCompleted => 'Completati';

  @override
  String filterFailed(int count) {
    return 'Non riusciti/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Nessun download in questo stato.';

  @override
  String get pauseAction => 'Pausa';

  @override
  String get resumeAction => 'Riprendi';

  @override
  String get cancelAction => 'Annulla';

  @override
  String get failureDetailsAction => 'Dettagli errore';

  @override
  String get browserAction => 'Browser';

  @override
  String get retryAction => 'Riprova';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Tentativi mirror — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Apri post nel browser';

  @override
  String etaSeconds(int seconds) {
    return '${seconds}s rimanenti';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s rimanenti';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m rimanenti';
  }

  @override
  String get statusQueued => 'In coda';

  @override
  String statusResolving(String host) {
    return 'Risoluzione ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Download';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads thread';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Singolo';
  }

  @override
  String statusCompleted(String host) {
    return 'Completato ($host)';
  }

  @override
  String get statusPaused => 'In pausa';

  @override
  String get statusSkippedDuplicate => 'Saltato (duplicato)';

  @override
  String get statusFailedDmca => 'DMCA / Rimosso';

  @override
  String get statusFailedBrowserRequired => 'Accesso browser richiesto';

  @override
  String get statusFailedRetryable => 'Non riuscito (ripetibile)';

  @override
  String get statusCancelled => 'Annullato';

  @override
  String get historySearchPlaceholder => 'Cerca nella cronologia download...';

  @override
  String historyTotalCount(int count) {
    return 'Totale $count';
  }

  @override
  String get clearHistory => 'Cancella cronologia';

  @override
  String get clearHistoryTooltip => 'Cancella tutta la cronologia';

  @override
  String get clearHistoryDialogTitle => 'Cancella tutta la cronologia';

  @override
  String get clearHistoryDialogMessage =>
      'Cancellare tutte le voci dalla cronologia dei download completati? (I file scaricati sul disco non verranno eliminati)';

  @override
  String get emptyHistory => 'Nessun download completato nella cronologia.';

  @override
  String get fileExistsBadge => 'File presente';

  @override
  String get fileMovedOrDeletedBadge => 'Spostato/Eliminato';

  @override
  String get deleteHistoryTooltip => 'Elimina voce';

  @override
  String get batchDialogTitle => 'Download batch';

  @override
  String batchDialogQuery(String query) {
    return 'Ricerca: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'elementi',
      one: 'elemento',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pagine',
      one: 'pagina',
    );
    return 'Risultati stimati: ~$items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Pagina iniziale';

  @override
  String get batchMaxPages => 'Pagine massime';

  @override
  String get batchMaxPagesHint => 'Tutte';

  @override
  String get batchMaxPosts => 'Post massimi';

  @override
  String get batchMaxPostsHint => 'Illimitati';

  @override
  String get batchPerPage => 'Per pagina (1–100)';

  @override
  String get batchPageDelayMs => 'Ritardo tra richieste di pagina (ms)';

  @override
  String get batchOrganizeMode => 'Organizzazione cartelle';

  @override
  String get batchSkipCompleted => 'Salta elementi già completati';

  @override
  String get batchSkipUnsupported =>
      'Salta elementi con soli mirror non supportati';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Salva in: $dir · Duplicati: $policy';
  }

  @override
  String get batchStartButton => 'Avvia download batch';

  @override
  String get batchEmptyQueryError => 'Il termine di ricerca è vuoto.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: inserisci un numero intero ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: inserisci un numero intero tra $min e $max.';
  }

  @override
  String get batchPhaseIdle => 'Inattivo';

  @override
  String get batchPhaseCrawling => 'Raccolta risultati di ricerca';

  @override
  String get batchPhaseDraining => 'Download batch in corso';

  @override
  String get batchPhaseCompleted => 'Batch completato';

  @override
  String get batchPhaseCancelled => 'Batch annullato';

  @override
  String get batchPhaseFailed => 'Errore batch';

  @override
  String batchBannerTitle(String query) {
    return 'Batch: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Errori pagina ($count)';
  }

  @override
  String get batchStopCrawling => 'Interrompi raccolta';

  @override
  String get batchCancelButton => 'Annulla batch';

  @override
  String get batchCancelDialogTitle => 'Annulla download batch';

  @override
  String get batchCancelDialogMessage =>
      'Interrompere la raccolta dei risultati di ricerca e annullare tutti i download rimanenti in questo batch?';

  @override
  String get batchCancelConfirm => 'Annulla batch';

  @override
  String batchCrawlSummary(
    int fetched,
    String total,
    int posts,
    int files,
    int enqueued,
  ) {
    return 'Pagine $fetched/$total · Trovati $posts post / $files file · In coda $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Completati $completed · Attivi/In coda $active · Saltati $skipped · Non riusciti $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Annullati $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Errori di recupero pagine batch ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Pagina $page';
  }
}
