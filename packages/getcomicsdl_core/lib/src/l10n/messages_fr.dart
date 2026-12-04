import 'core_messages.dart';

const CoreMessages coreMessagesFr = _CoreMessagesFr();

final class _CoreMessagesFr extends CoreMessages {
  const _CoreMessagesFr();

  @override
  String get languageCode => 'fr';

  @override
  String get alreadyCompletedSkipped => 'Déjà téléchargé (ignoré)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName ne permet pas le téléchargement automatique (navigateur requis)';

  @override
  String get duplicateFileExistsSkipped =>
      'Ignoré car le fichier existe déjà';

  @override
  String get notificationDownloadCompleteTitle => 'Téléchargement terminé';

  @override
  String get noDownloadLinksAvailable =>
      'Aucun lien de téléchargement disponible';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Impossible de télécharger depuis les miroirs automatiques (DMCA ou suppression)';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Il ne reste que des miroirs exigeant une connexion ou une vérification par navigateur';

  @override
  String get notificationBatchEndedTitle => 'Téléchargement par lot terminé';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Réussis : $completed · Échecs/DMCA : $failed · Ignorés : $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count ${count <= 1 ? 'terminé' : 'terminés'} ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) =>
      '$count ${count <= 1 ? 'ignoré' : 'ignorés'} (doublon)';

  @override
  String notificationFailedCount(int count) =>
      '$count ${count <= 1 ? 'échec' : 'échecs'}/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Téléchargements terminés (avec échecs)';

  @override
  String get batchPreparing => 'Préparation de la recherche par lot';

  @override
  String get batchNoPagesFetched =>
      'Impossible de récupérer les pages de recherche.';

  @override
  String get batchWaitingDownloads =>
      'En attente de la fin des téléchargements en file';

  @override
  String batchDryRunEstimate(int count) =>
      'Estimation : $count ${count <= 1 ? 'fichier' : 'fichiers'} à télécharger';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Recherche arrêtée. $enqueuedCount mis en file';

  @override
  String get batchCompleted => 'Lot terminé';

  @override
  String get batchCompletedWithPageErrors =>
      'Certaines pages ont échoué · Lot terminé';

  @override
  String batchFailed(Object error) => 'Échec du lot : $error';

  @override
  String get batchCancelled => 'Téléchargement par lot annulé.';

  @override
  String batchCancelFailed(Object error) =>
      'Impossible d\'annuler le lot : $error';

  @override
  String batchEndFailed(Object error) =>
      'Impossible de finaliser le lot : $error';

  @override
  String batchCrawlingPage(int page) => 'Recherche sur la page $page';

  @override
  String batchPageFailed(int page) =>
      'Échec de récupération de la page $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Recherche interrompue après l\'échec de la page $page.';

  @override
  String batchPageNoResults(int page) =>
      'Aucun résultat sur la page $page.';

  @override
  String batchPageDone(int page) => 'Page $page traitée';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active ${active <= 1 ? 'actif/en attente' : 'actifs/en attente'} · $paused en pause';

  @override
  String get batchTaskStreamClosed =>
      'Le flux des tâches de téléchargement s\'est fermé de façon inattendue.';
}
