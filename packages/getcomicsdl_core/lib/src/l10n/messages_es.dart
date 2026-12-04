import 'core_messages.dart';

const CoreMessages coreMessagesEs = _CoreMessagesEs();

final class _CoreMessagesEs extends CoreMessages {
  const _CoreMessagesEs();

  @override
  String get languageCode => 'es';

  @override
  String get alreadyCompletedSkipped => 'Ya descargado (omitido)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName no es compatible con la descarga automática (requiere navegador)';

  @override
  String get duplicateFileExistsSkipped =>
      'Omitido porque el archivo ya existe';

  @override
  String get notificationDownloadCompleteTitle => 'Descarga completada';

  @override
  String get noDownloadLinksAvailable => 'No hay enlaces de descarga disponibles';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'No se pudo descargar desde ningún servidor espejo automático por DMCA o eliminación';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Solo quedan servidores espejo que requieren inicio de sesión o verificación en el navegador';

  @override
  String get notificationBatchEndedTitle => 'Descarga por lotes finalizada';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Completados: $completed · Fallidos/DMCA: $failed · Omitidos: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      '$count ${count == 1 ? 'completado' : 'completados'} ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) =>
      '$count ${count == 1 ? 'omitido' : 'omitidos'} (duplicado)';

  @override
  String notificationFailedCount(int count) =>
      '$count ${count == 1 ? 'fallido' : 'fallidos'}/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Descargas completadas (con fallos)';

  @override
  String get batchPreparing => 'Preparando búsqueda por lotes';

  @override
  String get batchNoPagesFetched =>
      'No se pudo obtener ninguna página de búsqueda.';

  @override
  String get batchWaitingDownloads =>
      'Esperando a que finalicen las descargas en cola';

  @override
  String batchDryRunEstimate(int count) =>
      'Estimación: $count ${count == 1 ? 'archivo' : 'archivos'} para descargar';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Búsqueda detenida. $enqueuedCount en cola';

  @override
  String get batchCompleted => 'Lote completado';

  @override
  String get batchCompletedWithPageErrors =>
      'Algunas páginas fallaron · Lote finalizado';

  @override
  String batchFailed(Object error) => 'Error en el lote: $error';

  @override
  String get batchCancelled => 'Descarga por lotes cancelada.';

  @override
  String batchCancelFailed(Object error) =>
      'No se pudo cancelar el lote: $error';

  @override
  String batchEndFailed(Object error) =>
      'No se pudo finalizar el lote: $error';

  @override
  String batchCrawlingPage(int page) => 'Buscando en la página $page';

  @override
  String batchPageFailed(int page) => 'Error al obtener la página $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Búsqueda interrumpida por error al obtener la página $page.';

  @override
  String batchPageNoResults(int page) =>
      'No hay resultados de búsqueda en la página $page.';

  @override
  String batchPageDone(int page) => 'Página $page procesada';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active ${active == 1 ? 'activo' : 'activos'}/en cola · $paused ${paused == 1 ? 'pausado' : 'pausados'}';

  @override
  String get batchTaskStreamClosed =>
      'El flujo de tareas de descarga se cerró inesperadamente.';
}
