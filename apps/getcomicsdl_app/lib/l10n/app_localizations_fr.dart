// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navSearchQueue => 'Recherche & file';

  @override
  String get navSearchQueueShort => 'Recherche/File';

  @override
  String get navHistory => 'Historique';

  @override
  String get navHistoryShort => 'Historique';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get sidebarLibrary => 'Bibliothèque';

  @override
  String get macosNativeUi => 'UI native macOS';

  @override
  String get searchComicsPlaceholder => 'Rechercher des comics';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Titre ou mot-clé';

  @override
  String get clearSearchTooltip => 'Effacer la recherche';

  @override
  String get searchButton => 'Rechercher';

  @override
  String get initializingMessage =>
      'Initialisation du stockage et de la file de téléchargement...';

  @override
  String initializationError(String error) {
    return 'Erreur d\'initialisation : $error';
  }

  @override
  String get openFolderAction => 'Ouvrir le dossier';

  @override
  String get confirm => 'Confirmer';

  @override
  String get softwareUpdates => 'Mises à jour du logiciel';

  @override
  String get autoCheckUpdates => 'Rechercher automatiquement les mises à jour';

  @override
  String get autoDownloadUpdates =>
      'Télécharger automatiquement les mises à jour';

  @override
  String get checkUpdatesNow => 'Rechercher les mises à jour';

  @override
  String get upToDate => 'Vous utilisez la dernière version.';

  @override
  String get updatesUnavailable =>
      'Les mises à jour intégrées sont disponibles dans les versions distribuées.';

  @override
  String get updateSettingsError =>
      'Impossible d’accéder au service de mise à jour. Réessayez.';

  @override
  String get installAndRestart => 'Installer et redémarrer';

  @override
  String get appUpdateFailed =>
      'La mise à jour a échoué. Vérifiez les droits d’écriture du dossier AppImage et réessayez.';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get delete => 'Supprimer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get settingsLanguageSection => 'Langue';

  @override
  String get settingsAppLanguageTitle => 'Langue de l\'application';

  @override
  String get settingsAppLanguageSubtitle =>
      'Suit la langue du système au premier lancement (sinon en anglais)';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Style d\'interface (thème natif de la plateforme)';

  @override
  String get settingsDesktopToolkitTitle => 'Toolkit d\'interface bureau';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Basculez en direct entre les styles macOS (Cupertino Native), Windows (Fluent UI) et Linux (Yaru)';

  @override
  String get settingsStorageSection =>
      'Emplacement de stockage et organisation des fichiers';

  @override
  String get settingsDefaultFolder => 'Dossier de téléchargement par défaut';

  @override
  String get settingsChooseFolder => 'Choisir un dossier';

  @override
  String get settingsSelectThisFolder => 'Sélectionner ce dossier';

  @override
  String get settingsFolderOrganizeRule => 'Règle d\'organisation des dossiers';

  @override
  String get settingsDuplicatePolicy => 'Gestion des doublons';

  @override
  String get organizeFlat => 'Dossier unique';

  @override
  String get organizeByQuery => 'Par requête';

  @override
  String get organizeByPost => 'Par publication';

  @override
  String get organizeByQueryAndPost => 'Par requête / publication';

  @override
  String get duplicateSkip => 'Ignorer';

  @override
  String get duplicateOverwrite => 'Écraser';

  @override
  String get duplicateRename => 'Renommer avec un numéro';

  @override
  String get settingsMultiConnSection =>
      'Téléchargements haute vitesse multi-connexions';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Téléchargements simultanés : $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Connexions (threads) par fichier : $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Télécharge par segments parallèles si le serveur gère Range 206 (repli automatique en connexion unique en cas de HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Taille minimale pour le téléchargement segmenté : $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Reprendre automatiquement les téléchargements interrompus au démarrage';

  @override
  String get settingsNotificationSection =>
      'Notifications de fin de téléchargement';

  @override
  String get settingsNotificationMode => 'Mode de notification';

  @override
  String get notificationBatchSummary => 'Résumé à la fin de la file';

  @override
  String get notificationPerFile => 'À chaque fichier terminé';

  @override
  String get notificationOff => 'Désactivées';

  @override
  String get settingsNotifyOnFailure =>
      'Inclure les échecs / éléments DMCA dans les notifications';

  @override
  String get settingsNotifyOnlyBackground =>
      'Notification système uniquement en arrière-plan (bannière intégrée si la fenêtre est active)';

  @override
  String get settingsNotificationSound => 'Jouer un son de notification';

  @override
  String get settingsSendTestNotification => 'Envoyer une notification de test';

  @override
  String get testNotificationTitle => 'Notification de test GetComicsDL';

  @override
  String get testNotificationBody =>
      'Les notifications système de fin de téléchargement fonctionnent correctement.';

  @override
  String get settingsMirrorPrioritySection =>
      'Priorité des miroirs (glisser pour réordonner)';

  @override
  String get searchFieldPlaceholder =>
      'Rechercher par mots-clés (ex. : Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Mots-clés (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Organiser : $mode';
  }

  @override
  String get organizeToolbarLabel => 'Organiser';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Organiser : $mode';
  }

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectAllTooltip => 'Sélectionner tous les éléments chargés';

  @override
  String get deselectAllTooltip => 'Effacer toute la sélection';

  @override
  String resultsCountSummary(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      loaded,
      locale: localeName,
      other: 'résultats',
      one: 'résultat',
    );
    return '$loaded $_temp0 sur $total';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fichiers',
      one: 'fichier',
    );
    return 'Télécharger la sélection ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Télécharger';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fichiers',
      one: 'fichier',
    );
    return 'Télécharger la sélection ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Téléchargement par lot';

  @override
  String get batchRunning => 'Lot en cours';

  @override
  String get batchDownloadTooltip =>
      'Télécharger automatiquement par lot toutes les pages de la recherche actuelle';

  @override
  String get enqueuedBannerTitle => 'Ajouté à la file de téléchargement';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fichiers ajoutés',
      one: 'fichier ajouté',
    );
    return '$count $_temp0 à la file de téléchargement.';
  }

  @override
  String get batchErrorBannerTitle => 'Erreur de téléchargement par lot';

  @override
  String get emptySearchHintToolbar =>
      'Saisissez des mots-clés dans la barre de recherche (⌘F) pour trouver des comics.';

  @override
  String get emptySearchHintDefault =>
      'Saisissez des mots-clés dans la barre de recherche ci-dessus pour trouver des comics.';

  @override
  String noSearchResults(String query) {
    return 'Aucun résultat trouvé pour « $query ».';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Charger plus (page $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Une erreur est survenue lors de la recherche : $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Impossible de charger plus de pages : $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fichiers sélectionnés',
      one: 'fichier sélectionné',
    );
    return '$count $_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Recherche en cours...';

  @override
  String get openPostInBrowserTooltip =>
      'Ouvrir la publication dans le navigateur';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fichiers',
      one: 'fichier',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Téléchargé';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Partiel ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Aucun miroir auto (navigateur/connexion requis)';

  @override
  String get collapseFilesTooltip => 'Réduire la liste des fichiers';

  @override
  String get expandFilesTooltip =>
      'Développer pour sélectionner des fichiers individuellement';

  @override
  String get itemCompletedBadge => 'Terminé';

  @override
  String downloadQueueTitle(int count) {
    return 'File d\'attente ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Réessayer tous les échecs ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Relance des éléments en échec';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'éléments remis',
      one: 'élément remis',
    );
    return '$count $_temp0 en file d\'attente.';
  }

  @override
  String get pauseAllTooltip => 'Tout mettre en pause';

  @override
  String get resumeAllTooltip => 'Tout reprendre';

  @override
  String get cancelAllActiveTooltip =>
      'Annuler tous les éléments actifs ou en attente';

  @override
  String get cancelAllDialogTitle => 'Annuler toute la file d\'attente';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Annuler les $count éléments actifs ou en attente ?',
      one: 'Annuler $count élément actif ou en attente ?',
    );
    return '$_temp0';
  }

  @override
  String get cancelAllConfirm => 'Tout annuler';

  @override
  String get clearCompletedTooltip =>
      'Effacer les éléments terminés, ignorés ou annulés';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Traités : $done / $total';
  }

  @override
  String get filterAll => 'Tous';

  @override
  String filterActive(int count) {
    return 'En cours ($count)';
  }

  @override
  String get filterQueuedPaused => 'En attente / Pause';

  @override
  String get filterCompleted => 'Terminés';

  @override
  String filterFailed(int count) {
    return 'Échecs/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Aucun téléchargement avec ce statut.';

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Reprendre';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get failureDetailsAction => 'Détails de l\'échec';

  @override
  String get browserAction => 'Navigateur';

  @override
  String get retryAction => 'Réessayer';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Tentatives sur les miroirs — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Ouvrir dans le navigateur';

  @override
  String etaSeconds(int seconds) {
    return 'Il reste ${seconds}s';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return 'Il reste ${minutes}m ${seconds}s';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return 'Il reste ${hours}h ${minutes}m';
  }

  @override
  String get statusQueued => 'En attente';

  @override
  String statusResolving(String host) {
    return 'Résolution ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Téléchargement';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    String _temp0 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: 'threads',
      one: 'thread',
    );
    return '$host · $threads $_temp0';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Flux unique';
  }

  @override
  String statusCompleted(String host) {
    return 'Terminé ($host)';
  }

  @override
  String get statusPaused => 'En pause';

  @override
  String get statusSkippedDuplicate => 'Ignoré (doublon)';

  @override
  String get statusFailedDmca => 'DMCA / Supprimé';

  @override
  String get statusFailedBrowserRequired => 'Auth. navigateur requise';

  @override
  String get statusFailedRetryable => 'Échec (à réessayer)';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get historySearchPlaceholder => 'Rechercher dans l\'historique...';

  @override
  String historyTotalCount(int count) {
    return 'Total : $count';
  }

  @override
  String get clearHistory => 'Vider l\'historique';

  @override
  String get clearHistoryTooltip => 'Effacer tout l\'historique';

  @override
  String get clearHistoryDialogTitle => 'Effacer tout l\'historique';

  @override
  String get clearHistoryDialogMessage =>
      'Effacer toutes les entrées de l\'historique des téléchargements terminés ? (Les fichiers enregistrés sur le disque ne seront pas supprimés)';

  @override
  String get emptyHistory => 'Aucun téléchargement terminé dans l\'historique.';

  @override
  String get fileExistsBadge => 'Fichier présent';

  @override
  String get fileMovedOrDeletedBadge => 'Déplacé/Supprimé';

  @override
  String get deleteHistoryTooltip => 'Supprimer l\'entrée';

  @override
  String get batchDialogTitle => 'Téléchargement par lot';

  @override
  String batchDialogQuery(String query) {
    return 'Requête : « $query »';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'éléments',
      one: 'élément',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return 'Résultats estimés : ~$items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Page de début';

  @override
  String get batchMaxPages => 'Pages max.';

  @override
  String get batchMaxPagesHint => 'Toutes';

  @override
  String get batchMaxPosts => 'Publications max.';

  @override
  String get batchMaxPostsHint => 'Illimité';

  @override
  String get batchPerPage => 'Par page (1–100)';

  @override
  String get batchPageDelayMs => 'Délai entre pages (ms)';

  @override
  String get batchOrganizeMode => 'Organisation des dossiers';

  @override
  String get batchSkipCompleted => 'Ignorer les éléments déjà terminés';

  @override
  String get batchSkipUnsupported =>
      'Ignorer les éléments sans miroir automatique';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Enregistrer dans : $dir · Doublons : $policy';
  }

  @override
  String get batchStartButton => 'Lancer le téléchargement par lot';

  @override
  String get batchEmptyQueryError => 'La requête de recherche est vide.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label : saisissez un entier ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label : saisissez un entier entre $min et $max.';
  }

  @override
  String get batchPhaseIdle => 'Inactif';

  @override
  String get batchPhaseCrawling => 'Collecte des résultats';

  @override
  String get batchPhaseDraining => 'Téléchargement du lot';

  @override
  String get batchPhaseCompleted => 'Lot terminé';

  @override
  String get batchPhaseCancelled => 'Lot annulé';

  @override
  String get batchPhaseFailed => 'Erreur du lot';

  @override
  String batchBannerTitle(String query) {
    return 'Lot : « $query »';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Erreurs de page ($count)';
  }

  @override
  String get batchStopCrawling => 'Arrêter la collecte';

  @override
  String get batchCancelButton => 'Annuler le lot';

  @override
  String get batchCancelDialogTitle => 'Annuler le téléchargement par lot';

  @override
  String get batchCancelDialogMessage =>
      'Arrêter la collecte des résultats et annuler tous les téléchargements restants de ce lot ?';

  @override
  String get batchCancelConfirm => 'Annuler le lot';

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
      other: 'publications',
      one: 'publication',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'fichiers',
      one: 'fichier',
    );
    return 'Pages $fetched/$total · $posts $_temp0 / $files $_temp1 · En file : $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Terminés : $completed · Actifs/En attente : $active · Ignorés : $skipped · Échecs : $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Annulés : $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Erreurs de récupération des pages ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Page $page';
  }
}
