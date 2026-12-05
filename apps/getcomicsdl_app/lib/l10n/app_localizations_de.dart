// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navSearchQueue => 'Suche & Warteschlange';

  @override
  String get navSearchQueueShort => 'Suche/Warteschl.';

  @override
  String get navHistory => 'Download-Verlauf';

  @override
  String get navHistoryShort => 'Verlauf';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get sidebarLibrary => 'Bibliothek';

  @override
  String get macosNativeUi => 'Native macOS-UI';

  @override
  String get searchComicsPlaceholder => 'Comics suchen';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Titel oder Stichwort';

  @override
  String get clearSearchTooltip => 'Suche löschen';

  @override
  String get searchButton => 'Suchen';

  @override
  String get initializingMessage =>
      'Speicher und Download-Warteschlange werden initialisiert...';

  @override
  String initializationError(String error) {
    return 'Initialisierungsfehler: $error';
  }

  @override
  String get openFolderAction => 'Ordner öffnen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get softwareUpdates => 'Softwareupdates';

  @override
  String get autoCheckUpdates => 'Automatisch nach Updates suchen';

  @override
  String get autoDownloadUpdates => 'Updates automatisch laden';

  @override
  String get checkUpdatesNow => 'Jetzt nach Updates suchen';

  @override
  String get upToDate => 'Sie verwenden die aktuelle Version.';

  @override
  String get updatesUnavailable =>
      'In-App-Updates sind in den Veröffentlichungspaketen verfügbar.';

  @override
  String get updateSettingsError =>
      'Der Updater ist nicht erreichbar. Bitte erneut versuchen.';

  @override
  String get installAndRestart => 'Installieren und neu starten';

  @override
  String get appUpdateFailed =>
      'Update fehlgeschlagen. Prüfen Sie die Schreibrechte für den AppImage-Ordner und versuchen Sie es erneut.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get delete => 'Löschen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get settingsLanguageSection => 'Sprache';

  @override
  String get settingsAppLanguageTitle => 'App-Sprache';

  @override
  String get settingsAppLanguageSubtitle =>
      'Übernimmt beim ersten Start die Systemsprache (sonst Englisch)';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection => 'UI-Stil (Natives Plattform-Design)';

  @override
  String get settingsDesktopToolkitTitle => 'Desktop-UI-Toolkit';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Stile für macOS (Cupertino Native), Windows (Fluent UI) und Linux (Yaru) im laufenden Betrieb wechseln';

  @override
  String get settingsStorageSection => 'Speicherpfad & Dateiorganisation';

  @override
  String get settingsDefaultFolder => 'Standard-Downloadordner';

  @override
  String get settingsChooseFolder => 'Ordner wählen';

  @override
  String get settingsSelectThisFolder => 'Diesen Ordner wählen';

  @override
  String get settingsFolderOrganizeRule => 'Ordnerorganisation';

  @override
  String get settingsDuplicatePolicy => 'Umgang mit Duplikaten';

  @override
  String get organizeFlat => 'Einzelner Ordner';

  @override
  String get organizeByQuery => 'Nach Suchbegriff';

  @override
  String get organizeByPost => 'Nach Beitrag';

  @override
  String get organizeByQueryAndPost => 'Nach Suchbegriff / Beitrag';

  @override
  String get duplicateSkip => 'Überspringen';

  @override
  String get duplicateOverwrite => 'Überschreiben';

  @override
  String get duplicateRename => 'Mit Nummer umbenennen';

  @override
  String get settingsMultiConnSection =>
      'Schnelle Downloads mit mehreren Verbindungen';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Gleichzeitige Datei-Downloads: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Verbindungen (Threads) pro Datei: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Lädt Dateien in parallelen Segmenten herunter, wenn der Server Range 206 unterstützt (automatischer Wechsel auf Einzelverbindung bei HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Mindestgröße für segmentierten Download: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Unterbrochene Downloads beim Start automatisch fortsetzen';

  @override
  String get settingsNotificationSection =>
      'Benachrichtigungen bei Download-Abschluss';

  @override
  String get settingsNotificationMode => 'Benachrichtigungsmodus';

  @override
  String get notificationBatchSummary =>
      'Zusammenfassung nach Abschluss der Warteschlange';

  @override
  String get notificationPerFile => 'Pro abgeschlossener Datei';

  @override
  String get notificationOff => 'Aus';

  @override
  String get settingsNotifyOnFailure =>
      'Fehlgeschlagene/DMCA-Einträge in Benachrichtigungen einbeziehen';

  @override
  String get settingsNotifyOnlyBackground =>
      'Systembenachrichtigung nur im Hintergrund (In-App-Banner bei Fokus)';

  @override
  String get settingsNotificationSound => 'Benachrichtigungston abspielen';

  @override
  String get settingsSendTestNotification => 'Testbenachrichtigung senden';

  @override
  String get testNotificationTitle => 'GetComicsDL: Testbenachrichtigung';

  @override
  String get testNotificationBody =>
      'Systembenachrichtigungen für abgeschlossene Downloads funktionieren einwandfrei.';

  @override
  String get settingsMirrorPrioritySection =>
      'Mirror-Priorität (zum Sortieren ziehen)';

  @override
  String get searchFieldPlaceholder =>
      'Suchbegriffe eingeben (z. B. Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Suchbegriffe (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Organisieren: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Organisieren';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Organisieren: $mode';
  }

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get deselectAll => 'Auswahl aufheben';

  @override
  String get selectAllTooltip => 'Alle geladenen Einträge auswählen';

  @override
  String get deselectAllTooltip => 'Gesamte Auswahl aufheben';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded von $total Ergebnissen';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return 'Auswahl herunterladen ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Auswahl herunterladen';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return 'Auswahl herunterladen ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Batch-Download';

  @override
  String get batchRunning => 'Batch läuft';

  @override
  String get batchDownloadTooltip =>
      'Alle Seiten der aktuellen Suche automatisch gesammelt herunterladen';

  @override
  String get enqueuedBannerTitle => 'Zur Warteschlange hinzugefügt';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return '$count $_temp0 zur Download-Warteschlange hinzugefügt.';
  }

  @override
  String get batchErrorBannerTitle => 'Batch-Download-Fehler';

  @override
  String get emptySearchHintToolbar =>
      'Geben Sie Suchbegriffe in das Suchfeld der Symbolleiste (⌘F) ein, um Comics zu finden.';

  @override
  String get emptySearchHintDefault =>
      'Geben Sie Suchbegriffe in das Suchfeld oben ein, um Comics zu finden.';

  @override
  String noSearchResults(String query) {
    return 'Keine Suchergebnisse für „$query“ gefunden.';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Mehr laden (Seite $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Fehler bei der Suche: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Weitere Seiten konnten nicht geladen werden: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return '$count $_temp0 ausgewählt · $organizeMode';
  }

  @override
  String get searchingStatus => 'Suche läuft...';

  @override
  String get openPostInBrowserTooltip => 'Beitrag im Browser öffnen';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Heruntergeladen';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Teilweise ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Keine Auto-Mirrors (Browser/Login nötig)';

  @override
  String get collapseFilesTooltip => 'Dateiliste einklappen';

  @override
  String get expandFilesTooltip =>
      'Ausklappen, um einzelne Dateien auszuwählen';

  @override
  String get itemCompletedBadge => 'Abgeschlossen';

  @override
  String downloadQueueTitle(int count) {
    return 'Warteschlange ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Alle fehlgeschlagenen Einträge wiederholen ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Fehlgeschlagene wiederholen';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Einträge',
      one: 'Eintrag',
    );
    return '$count $_temp0 erneut eingereiht.';
  }

  @override
  String get pauseAllTooltip => 'Alle pausieren';

  @override
  String get resumeAllTooltip => 'Alle fortsetzen';

  @override
  String get cancelAllActiveTooltip =>
      'Alle aktiven/wartenden Einträge abbrechen';

  @override
  String get cancelAllDialogTitle => 'Gesamte Download-Warteschlange abbrechen';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count aktiven oder wartenden Einträge abbrechen?',
      one: '$count aktiven oder wartenden Eintrag abbrechen?',
    );
    return '$_temp0';
  }

  @override
  String get cancelAllConfirm => 'Alle abbrechen';

  @override
  String get clearCompletedTooltip =>
      'Abgeschlossene/Übersprungene/Abgebrochene entfernen';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Verarbeitet: $done / $total';
  }

  @override
  String get filterAll => 'Alle';

  @override
  String filterActive(int count) {
    return 'Aktiv ($count)';
  }

  @override
  String get filterQueuedPaused => 'Wartend/Pausiert';

  @override
  String get filterCompleted => 'Abgeschlossen';

  @override
  String filterFailed(int count) {
    return 'Fehler/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Keine Downloads in diesem Status.';

  @override
  String get pauseAction => 'Pausieren';

  @override
  String get resumeAction => 'Fortsetzen';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get failureDetailsAction => 'Fehlerdetails';

  @override
  String get browserAction => 'Browser';

  @override
  String get retryAction => 'Wiederholen';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Mirror-Versuche — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Beitrag im Browser öffnen';

  @override
  String etaSeconds(int seconds) {
    return 'noch ${seconds}s';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return 'noch ${minutes}m ${seconds}s';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return 'noch ${hours}h ${minutes}m';
  }

  @override
  String get statusQueued => 'Wartend';

  @override
  String statusResolving(String host) {
    return 'Auflösen ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Download';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    String _temp0 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: '$threads Threads',
      one: '$threads Thread',
    );
    return '$host · $_temp0';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Einzelverb.';
  }

  @override
  String statusCompleted(String host) {
    return 'Abgeschlossen ($host)';
  }

  @override
  String get statusPaused => 'Pausiert';

  @override
  String get statusSkippedDuplicate => 'Übersprungen (Duplikat)';

  @override
  String get statusFailedDmca => 'DMCA / Entfernt';

  @override
  String get statusFailedBrowserRequired => 'Browser-Auth nötig';

  @override
  String get statusFailedRetryable => 'Fehler (wiederholbar)';

  @override
  String get statusCancelled => 'Abgebrochen';

  @override
  String get historySearchPlaceholder => 'Download-Verlauf durchsuchen...';

  @override
  String historyTotalCount(int count) {
    return 'Gesamt: $count';
  }

  @override
  String get clearHistory => 'Verlauf löschen';

  @override
  String get clearHistoryTooltip => 'Gesamten Verlauf löschen';

  @override
  String get clearHistoryDialogTitle => 'Gesamten Verlauf löschen';

  @override
  String get clearHistoryDialogMessage =>
      'Alle Einträge abgeschlossener Downloads aus dem Verlauf löschen? (Heruntergeladene Dateien auf dem Datenträger werden nicht gelöscht)';

  @override
  String get emptyHistory => 'Noch keine abgeschlossenen Downloads im Verlauf.';

  @override
  String get fileExistsBadge => 'Datei vorhanden';

  @override
  String get fileMovedOrDeletedBadge => 'Verschoben/Gelöscht';

  @override
  String get deleteHistoryTooltip => 'Eintrag löschen';

  @override
  String get batchDialogTitle => 'Batch-Download';

  @override
  String batchDialogQuery(String query) {
    return 'Suchbegriff: „$query“';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'Einträge',
      one: 'Eintrag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Seiten',
      one: 'Seite',
    );
    return 'Geschätzte Ergebnisse: ca. $items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Erste Seite';

  @override
  String get batchMaxPages => 'Max. Seiten';

  @override
  String get batchMaxPagesHint => 'Alle';

  @override
  String get batchMaxPosts => 'Max. Beiträge';

  @override
  String get batchMaxPostsHint => 'Unbegrenzt';

  @override
  String get batchPerPage => 'Pro Seite (1–100)';

  @override
  String get batchPageDelayMs => 'Seitenabfrage-Verzögerung (ms)';

  @override
  String get batchOrganizeMode => 'Ordnerorganisation';

  @override
  String get batchSkipCompleted =>
      'Bereits abgeschlossene Einträge überspringen';

  @override
  String get batchSkipUnsupported =>
      'Einträge ohne unterstützte Mirrors überspringen';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Speicherort: $dir · Duplikatregel: $policy';
  }

  @override
  String get batchStartButton => 'Batch-Download starten';

  @override
  String get batchEmptyQueryError => 'Der Suchbegriff ist leer.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: Geben Sie eine ganze Zahl ≥ $min ein.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: Geben Sie eine ganze Zahl zwischen $min und $max ein.';
  }

  @override
  String get batchPhaseIdle => 'Leerlauf';

  @override
  String get batchPhaseCrawling => 'Suchergebnisse werden gesammelt';

  @override
  String get batchPhaseDraining => 'Batch-Download läuft';

  @override
  String get batchPhaseCompleted => 'Batch abgeschlossen';

  @override
  String get batchPhaseCancelled => 'Batch abgebrochen';

  @override
  String get batchPhaseFailed => 'Batch-Fehler';

  @override
  String batchBannerTitle(String query) {
    return 'Batch: „$query“';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Seitenfehler ($count)';
  }

  @override
  String get batchStopCrawling => 'Sammeln stoppen';

  @override
  String get batchCancelButton => 'Batch abbrechen';

  @override
  String get batchCancelDialogTitle => 'Batch-Download abbrechen';

  @override
  String get batchCancelDialogMessage =>
      'Das Sammeln der Suchergebnisse beenden und alle verbleibenden Downloads in diesem Batch abbrechen?';

  @override
  String get batchCancelConfirm => 'Batch abbrechen';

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
      other: 'Beiträge',
      one: 'Beitrag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'Dateien',
      one: 'Datei',
    );
    return 'Seiten $fetched/$total · Gefunden: $posts $_temp0 / $files $_temp1 · Eingereiht: $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Fertig: $completed · Aktiv/Wartend: $active · Übersprungen: $skipped · Fehler: $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Abgebrochen: $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Seitenfehler beim Batch-Abruf ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Seite $page';
  }
}
