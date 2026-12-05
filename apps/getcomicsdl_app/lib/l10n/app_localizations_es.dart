// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navSearchQueue => 'Búsqueda y cola';

  @override
  String get navSearchQueueShort => 'Buscar/Cola';

  @override
  String get navHistory => 'Historial de descargas';

  @override
  String get navHistoryShort => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get sidebarLibrary => 'Biblioteca';

  @override
  String get macosNativeUi => 'UI nativa de macOS';

  @override
  String get searchComicsPlaceholder => 'Buscar cómics';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Título o palabra clave';

  @override
  String get clearSearchTooltip => 'Borrar búsqueda';

  @override
  String get searchButton => 'Buscar';

  @override
  String get initializingMessage =>
      'Inicializando almacenamiento y cola de descargas...';

  @override
  String initializationError(String error) {
    return 'Error de inicialización: $error';
  }

  @override
  String get openFolderAction => 'Abrir carpeta';

  @override
  String get confirm => 'Confirmar';

  @override
  String get softwareUpdates => 'Actualizaciones de software';

  @override
  String get autoCheckUpdates => 'Buscar actualizaciones automáticamente';

  @override
  String get autoDownloadUpdates => 'Descargar actualizaciones automáticamente';

  @override
  String get checkUpdatesNow => 'Buscar actualizaciones ahora';

  @override
  String get upToDate => 'Tienes la última versión.';

  @override
  String get updatesUnavailable =>
      'Las actualizaciones integradas están disponibles en los paquetes de distribución.';

  @override
  String get updateSettingsError =>
      'No se pudo acceder al actualizador. Inténtalo de nuevo.';

  @override
  String get installAndRestart => 'Instalar y reiniciar';

  @override
  String get appUpdateFailed =>
      'Error al actualizar. Comprueba los permisos de escritura de la carpeta de la AppImage y vuelve a intentarlo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get delete => 'Eliminar';

  @override
  String get refresh => 'Actualizar';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get settingsAppLanguageTitle => 'Idioma de la aplicación';

  @override
  String get settingsAppLanguageSubtitle =>
      'Sigue el idioma del sistema operativo al iniciar por primera vez (inglés si no es compatible)';

  @override
  String get languageSystem => 'Predeterminado del sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Estilo de interfaz (tema nativo de la plataforma)';

  @override
  String get settingsDesktopToolkitTitle => 'Kit de UI de escritorio';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Cambia en tiempo real entre los estilos de macOS (Cupertino Native), Windows (Fluent UI) y Linux (Yaru)';

  @override
  String get settingsStorageSection =>
      'Ruta de almacenamiento y organización de archivos';

  @override
  String get settingsDefaultFolder => 'Carpeta de descargas predeterminada';

  @override
  String get settingsChooseFolder => 'Elegir carpeta';

  @override
  String get settingsSelectThisFolder => 'Seleccionar esta carpeta';

  @override
  String get settingsFolderOrganizeRule => 'Regla de organización de carpetas';

  @override
  String get settingsDuplicatePolicy => 'Política de archivos duplicados';

  @override
  String get organizeFlat => 'Carpeta única';

  @override
  String get organizeByQuery => 'Por búsqueda';

  @override
  String get organizeByPost => 'Por publicación';

  @override
  String get organizeByQueryAndPost => 'Por búsqueda / publicación';

  @override
  String get duplicateSkip => 'Omitir';

  @override
  String get duplicateOverwrite => 'Sobrescribir';

  @override
  String get duplicateRename => 'Renombrar con número';

  @override
  String get settingsMultiConnSection =>
      'Descargas multiconexión de alta velocidad';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Descargas simultáneas de archivos: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Conexiones (hilos) por archivo: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Descarga en segmentos paralelos si el servidor admite Range 206 (cambia automáticamente a conexión única ante HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Tamaño mínimo de archivo para descarga segmentada: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Reanudar automáticamente las descargas interrumpidas al iniciar';

  @override
  String get settingsNotificationSection =>
      'Notificaciones de descarga completada';

  @override
  String get settingsNotificationMode => 'Modo de notificación';

  @override
  String get notificationBatchSummary => 'Resumen al finalizar la cola';

  @override
  String get notificationPerFile => 'Por cada archivo completado';

  @override
  String get notificationOff => 'Desactivado';

  @override
  String get settingsNotifyOnFailure =>
      'Incluir elementos fallidos/DMCA en las notificaciones';

  @override
  String get settingsNotifyOnlyBackground =>
      'Notificación del sistema solo en segundo plano (banner en la app cuando está activa)';

  @override
  String get settingsNotificationSound => 'Reproducir sonido de notificación';

  @override
  String get settingsSendTestNotification => 'Enviar notificación de prueba';

  @override
  String get testNotificationTitle => 'Notificación de prueba de GetComicsDL';

  @override
  String get testNotificationBody =>
      'Las notificaciones del sistema al completar descargas funcionan correctamente.';

  @override
  String get settingsMirrorPrioritySection =>
      'Prioridad de servidores espejo (arrastrar para reordenar)';

  @override
  String get searchFieldPlaceholder =>
      'Buscar palabras clave (p. ej., Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Palabras clave (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Organizar: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Organizar';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Organizar: $mode';
  }

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get deselectAll => 'Deseleccionar';

  @override
  String get selectAllTooltip => 'Seleccionar todos los elementos cargados';

  @override
  String get deselectAllTooltip => 'Deseleccionar todo';

  @override
  String resultsCountSummary(int total, int loaded) {
    return '$loaded de $total resultados';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'archivos',
      one: 'archivo',
    );
    return 'Descargar selección ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Descargar selección';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'archivos',
      one: 'archivo',
    );
    return 'Descargar selección ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Descarga por lotes';

  @override
  String get batchRunning => 'Lote en curso';

  @override
  String get batchDownloadTooltip =>
      'Descargar automáticamente por lotes todas las páginas de la búsqueda actual';

  @override
  String get enqueuedBannerTitle => 'Añadido a la cola de descargas';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'añadieron',
      one: 'añadió',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'archivos',
      one: 'archivo',
    );
    return 'Se $_temp0 $count $_temp1 a la cola de descargas.';
  }

  @override
  String get batchErrorBannerTitle => 'Error en la descarga por lotes';

  @override
  String get emptySearchHintToolbar =>
      'Escribe palabras clave en la barra de búsqueda superior (⌘F) para buscar cómics.';

  @override
  String get emptySearchHintDefault =>
      'Escribe palabras clave en la barra de búsqueda superior para buscar cómics.';

  @override
  String noSearchResults(String query) {
    return 'No se encontraron resultados para \"$query\".';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Cargar más (página $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Se produjo un error al buscar: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'No se pudieron cargar más páginas: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'archivos seleccionados',
      one: 'archivo seleccionado',
    );
    return '$count $_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Buscando...';

  @override
  String get openPostInBrowserTooltip => 'Abrir publicación en el navegador';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'archivos',
      one: 'archivo',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Descargado';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Parcial ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Sin espejos automáticos (navegador o inicio de sesión)';

  @override
  String get collapseFilesTooltip => 'Contraer lista de archivos';

  @override
  String get expandFilesTooltip =>
      'Expandir para seleccionar archivos individuales';

  @override
  String get itemCompletedBadge => 'Completado';

  @override
  String downloadQueueTitle(int count) {
    return 'Cola de descargas ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Reintentar todos los elementos fallidos ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Reintentando elementos fallidos';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'volvieron a añadir',
      one: 'volvió a añadir',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementos',
      one: 'elemento',
    );
    return 'Se $_temp0 $count $_temp1 a la cola.';
  }

  @override
  String get pauseAllTooltip => 'Pausar todo';

  @override
  String get resumeAllTooltip => 'Reanudar todo';

  @override
  String get cancelAllActiveTooltip =>
      'Cancelar todos los elementos activos o en cola';

  @override
  String get cancelAllDialogTitle => 'Cancelar toda la cola de descargas';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'los $count elementos activos o en cola',
      one: '$count elemento activo o en cola',
    );
    return '¿Cancelar $_temp0?';
  }

  @override
  String get cancelAllConfirm => 'Cancelar todo';

  @override
  String get clearCompletedTooltip =>
      'Limpiar completados, omitidos y cancelados';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Procesados $done / $total';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String filterActive(int count) {
    return 'Activos ($count)';
  }

  @override
  String get filterQueuedPaused => 'En cola/Pausados';

  @override
  String get filterCompleted => 'Completados';

  @override
  String filterFailed(int count) {
    return 'Fallidos/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'No hay descargas en este estado.';

  @override
  String get pauseAction => 'Pausar';

  @override
  String get resumeAction => 'Reanudar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get failureDetailsAction => 'Detalles del fallo';

  @override
  String get browserAction => 'Navegador';

  @override
  String get retryAction => 'Reintentar';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Intentos de servidor espejo — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Abrir publicación en el navegador';

  @override
  String etaSeconds(int seconds) {
    return '${seconds}s restantes';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s restantes';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m restantes';
  }

  @override
  String get statusQueued => 'En cola';

  @override
  String statusResolving(String host) {
    return 'Resolviendo ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Descargando';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    return '$host · $threads hilos';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 1 conexión';
  }

  @override
  String statusCompleted(String host) {
    return 'Completado ($host)';
  }

  @override
  String get statusPaused => 'Pausado';

  @override
  String get statusSkippedDuplicate => 'Omitido (duplicado)';

  @override
  String get statusFailedDmca => 'DMCA / Eliminado';

  @override
  String get statusFailedBrowserRequired => 'Autenticación en navegador';

  @override
  String get statusFailedRetryable => 'Fallido (se puede reintentar)';

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get historySearchPlaceholder =>
      'Buscar en el historial de descargas...';

  @override
  String historyTotalCount(int count) {
    return 'Total: $count';
  }

  @override
  String get clearHistory => 'Borrar historial';

  @override
  String get clearHistoryTooltip => 'Borrar todo el historial';

  @override
  String get clearHistoryDialogTitle => 'Borrar todo el historial';

  @override
  String get clearHistoryDialogMessage =>
      '¿Borrar todas las entradas del historial de descargas completadas? (Los archivos descargados en el disco no se eliminarán)';

  @override
  String get emptyHistory => 'Aún no hay historial de descargas completadas.';

  @override
  String get fileExistsBadge => 'Archivo en disco';

  @override
  String get fileMovedOrDeletedBadge => 'Movido/Eliminado';

  @override
  String get deleteHistoryTooltip => 'Eliminar entrada';

  @override
  String get batchDialogTitle => 'Descarga por lotes';

  @override
  String batchDialogQuery(String query) {
    return 'Búsqueda: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'elementos',
      one: 'elemento',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'páginas',
      one: 'página',
    );
    return 'Resultados estimados: ~$items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Página inicial';

  @override
  String get batchMaxPages => 'Máximo de páginas';

  @override
  String get batchMaxPagesHint => 'Todas';

  @override
  String get batchMaxPosts => 'Máximo de publicaciones';

  @override
  String get batchMaxPostsHint => 'Sin límite';

  @override
  String get batchPerPage => 'Por página (1–100)';

  @override
  String get batchPageDelayMs => 'Espera entre páginas (ms)';

  @override
  String get batchOrganizeMode => 'Organización de carpetas';

  @override
  String get batchSkipCompleted => 'Omitir elementos ya completados';

  @override
  String get batchSkipUnsupported =>
      'Omitir elementos que solo tengan espejos no compatibles';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Guardar en: $dir · Política de duplicados: $policy';
  }

  @override
  String get batchStartButton => 'Iniciar descarga por lotes';

  @override
  String get batchEmptyQueryError => 'La consulta de búsqueda está vacía.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: indica un número entero ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: indica un número entero entre $min y $max.';
  }

  @override
  String get batchPhaseIdle => 'Inactivo';

  @override
  String get batchPhaseCrawling => 'Recopilando resultados';

  @override
  String get batchPhaseDraining => 'Descargando por lotes';

  @override
  String get batchPhaseCompleted => 'Lote completado';

  @override
  String get batchPhaseCancelled => 'Lote cancelado';

  @override
  String get batchPhaseFailed => 'Error en el lote';

  @override
  String batchBannerTitle(String query) {
    return 'Lote: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Errores de página ($count)';
  }

  @override
  String get batchStopCrawling => 'Detener recopilación';

  @override
  String get batchCancelButton => 'Cancelar lote';

  @override
  String get batchCancelDialogTitle => 'Cancelar descarga por lotes';

  @override
  String get batchCancelDialogMessage =>
      '¿Detener la recopilación de resultados y cancelar todas las descargas restantes de este lote?';

  @override
  String get batchCancelConfirm => 'Cancelar lote';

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
      other: 'publicaciones',
      one: 'publicación',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'archivos',
      one: 'archivo',
    );
    return 'Páginas $fetched/$total · $posts $_temp0 / $files $_temp1 · En cola: $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Completados: $completed · Activos/En cola: $active · Omitidos: $skipped · Fallidos: $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Cancelados: $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Errores al obtener páginas del lote ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Página $page';
  }
}
