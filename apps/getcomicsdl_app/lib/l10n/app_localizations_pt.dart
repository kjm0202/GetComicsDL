// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navSearchQueue => 'Busca e Fila';

  @override
  String get navSearchQueueShort => 'Busca/Fila';

  @override
  String get navHistory => 'Histórico de Downloads';

  @override
  String get navHistoryShort => 'Histórico';

  @override
  String get navSettings => 'Configurações';

  @override
  String get sidebarLibrary => 'Biblioteca';

  @override
  String get macosNativeUi => 'UI nativa do macOS';

  @override
  String get searchComicsPlaceholder => 'Buscar quadrinhos';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Título ou palavra-chave';

  @override
  String get clearSearchTooltip => 'Limpar busca';

  @override
  String get searchButton => 'Buscar';

  @override
  String get initializingMessage =>
      'Inicializando armazenamento e fila de downloads...';

  @override
  String initializationError(String error) {
    return 'Erro de inicialização: $error';
  }

  @override
  String get openFolderAction => 'Abrir pasta';

  @override
  String get confirm => 'Confirmar';

  @override
  String get softwareUpdates => 'Atualizações de software';

  @override
  String get autoCheckUpdates => 'Verificar atualizações automaticamente';

  @override
  String get autoDownloadUpdates => 'Baixar atualizações automaticamente';

  @override
  String get checkUpdatesNow => 'Verificar atualizações agora';

  @override
  String get upToDate => 'Você está usando a versão mais recente.';

  @override
  String get updatesUnavailable =>
      'As atualizações no aplicativo estão disponíveis nos pacotes de distribuição.';

  @override
  String get updateSettingsError =>
      'Não foi possível acessar o atualizador. Tente novamente.';

  @override
  String get installAndRestart => 'Instalar e reiniciar';

  @override
  String get appUpdateFailed =>
      'Falha na atualização. Confira as permissões de gravação da pasta do AppImage e tente novamente.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get delete => 'Excluir';

  @override
  String get refresh => 'Atualizar';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get settingsAppLanguageTitle => 'Idioma do aplicativo';

  @override
  String get settingsAppLanguageSubtitle =>
      'Segue o idioma do sistema na primeira execução (usa inglês se indisponível)';

  @override
  String get languageSystem => 'Padrão do sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Estilo da interface (tema nativo da plataforma)';

  @override
  String get settingsDesktopToolkitTitle => 'Toolkit de interface desktop';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Alterne em tempo real entre os estilos macOS (Cupertino Native), Windows (Fluent UI) e Linux (Yaru)';

  @override
  String get settingsStorageSection =>
      'Caminho de armazenamento e organização de arquivos';

  @override
  String get settingsDefaultFolder => 'Pasta padrão de downloads';

  @override
  String get settingsChooseFolder => 'Escolher pasta';

  @override
  String get settingsSelectThisFolder => 'Selecionar esta pasta';

  @override
  String get settingsFolderOrganizeRule => 'Regra de organização de pastas';

  @override
  String get settingsDuplicatePolicy => 'Política para arquivos duplicados';

  @override
  String get organizeFlat => 'Pasta única';

  @override
  String get organizeByQuery => 'Por busca';

  @override
  String get organizeByPost => 'Por publicação';

  @override
  String get organizeByQueryAndPost => 'Por busca / publicação';

  @override
  String get duplicateSkip => 'Ignorar';

  @override
  String get duplicateOverwrite => 'Sobrescrever';

  @override
  String get duplicateRename => 'Renomear com número';

  @override
  String get settingsMultiConnSection =>
      'Downloads multiconexão de alta velocidade';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Downloads simultâneos de arquivos: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Conexões (threads) por arquivo: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Baixa em segmentos paralelos quando o servidor suporta Range 206 (alterna automaticamente para conexão única em caso de HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Tamanho mínimo para download segmentado: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Retomar automaticamente downloads interrompidos ao iniciar';

  @override
  String get settingsNotificationSection =>
      'Notificações de conclusão de download';

  @override
  String get settingsNotificationMode => 'Modo de notificação';

  @override
  String get notificationBatchSummary => 'Resumo ao concluir a fila';

  @override
  String get notificationPerFile => 'A cada arquivo concluído';

  @override
  String get notificationOff => 'Desativado';

  @override
  String get settingsNotifyOnFailure =>
      'Incluir itens com falha/DMCA nas notificações';

  @override
  String get settingsNotifyOnlyBackground =>
      'Notificação do sistema apenas em segundo plano (banner no app quando em foco)';

  @override
  String get settingsNotificationSound => 'Reproduzir som de notificação';

  @override
  String get settingsSendTestNotification => 'Enviar notificação de teste';

  @override
  String get testNotificationTitle => 'Notificação de teste do GetComicsDL';

  @override
  String get testNotificationBody =>
      'As notificações do sistema para downloads concluídos estão funcionando corretamente.';

  @override
  String get settingsMirrorPrioritySection =>
      'Prioridade de espelhos (arraste para reordenar)';

  @override
  String get searchFieldPlaceholder =>
      'Palavras-chave (ex.: Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Palavras-chave (Batman, Saga...)';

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
  String get selectAll => 'Selecionar tudo';

  @override
  String get deselectAll => 'Desmarcar tudo';

  @override
  String get selectAllTooltip => 'Selecionar todos os itens carregados';

  @override
  String get deselectAllTooltip => 'Limpar todas as seleções';

  @override
  String resultsCountSummary(int total, int loaded) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'resultados',
      one: 'resultado',
      zero: 'resultados',
    );
    return '$loaded de $total $_temp0';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'arquivos',
      one: 'arquivo',
      zero: 'arquivos',
    );
    return 'Baixar selecionados ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Baixar selecionados';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'arquivos',
      one: 'arquivo',
      zero: 'arquivos',
    );
    return 'Baixar selecionados ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Download em lote';

  @override
  String get batchRunning => 'Lote em andamento';

  @override
  String get batchDownloadTooltip =>
      'Baixar automaticamente em lote todas as páginas da busca atual';

  @override
  String get enqueuedBannerTitle => 'Adicionado à fila de downloads';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'arquivos adicionados',
      one: 'arquivo adicionado',
      zero: 'arquivos adicionados',
    );
    return '$count $_temp0 à fila de downloads.';
  }

  @override
  String get batchErrorBannerTitle => 'Erro no download em lote';

  @override
  String get emptySearchHintToolbar =>
      'Digite palavras-chave no campo de busca da barra de ferramentas (⌘F) para encontrar quadrinhos.';

  @override
  String get emptySearchHintDefault =>
      'Digite palavras-chave no campo de busca acima para encontrar quadrinhos.';

  @override
  String noSearchResults(String query) {
    return 'Nenhum resultado encontrado para \"$query\".';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Carregar mais (Página $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Ocorreu um erro durante a busca: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Falha ao carregar mais páginas: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'arquivos selecionados',
      one: 'arquivo selecionado',
      zero: 'arquivos selecionados',
    );
    return '$count $_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Buscando...';

  @override
  String get openPostInBrowserTooltip => 'Abrir publicação no navegador';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'arquivos',
      one: 'arquivo',
      zero: 'arquivos',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Baixado';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Parcial ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge =>
      'Sem espelhos automáticos (requer navegador/login)';

  @override
  String get collapseFilesTooltip => 'Recolher lista de arquivos';

  @override
  String get expandFilesTooltip =>
      'Expandir para selecionar arquivos individuais';

  @override
  String get itemCompletedBadge => 'Concluído';

  @override
  String downloadQueueTitle(int count) {
    return 'Fila de downloads ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Tentar novamente todos os itens com falha ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Tentando novamente itens com falha';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'itens recolocados',
      one: 'item recolocado',
      zero: 'itens recolocados',
    );
    return '$count $_temp0 na fila.';
  }

  @override
  String get pauseAllTooltip => 'Pausar tudo';

  @override
  String get resumeAllTooltip => 'Retomar tudo';

  @override
  String get cancelAllActiveTooltip => 'Cancelar todos os itens ativos/na fila';

  @override
  String get cancelAllDialogTitle => 'Cancelar toda a fila de downloads';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cancelar todos os $count itens ativos ou na fila?',
      one: 'Cancelar $count item ativo ou na fila?',
      zero: 'Cancelar 0 itens ativos ou na fila?',
    );
    return '$_temp0';
  }

  @override
  String get cancelAllConfirm => 'Cancelar tudo';

  @override
  String get clearCompletedTooltip => 'Limpar concluídos/ignorados/cancelados';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Processados $done / $total';
  }

  @override
  String get filterAll => 'Todos';

  @override
  String filterActive(int count) {
    return 'Ativos ($count)';
  }

  @override
  String get filterQueuedPaused => 'Na fila/Pausados';

  @override
  String get filterCompleted => 'Concluídos';

  @override
  String filterFailed(int count) {
    return 'Falhas/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Nenhum download neste status.';

  @override
  String get pauseAction => 'Pausar';

  @override
  String get resumeAction => 'Retomar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get failureDetailsAction => 'Detalhes da falha';

  @override
  String get browserAction => 'Navegador';

  @override
  String get retryAction => 'Repetir';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Tentativas nos espelhos — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Abrir publicação no navegador';

  @override
  String etaSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '${seconds}s restantes',
      one: '${seconds}s restante',
      zero: '0s restantes',
    );
    return '$_temp0';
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
  String get statusQueued => 'Na fila';

  @override
  String statusResolving(String host) {
    return 'Resolvendo ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Baixando';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    String _temp0 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: 'conexões',
      one: 'conexão',
      zero: 'conexões',
    );
    return '$host · $threads $_temp0';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · Conexão única';
  }

  @override
  String statusCompleted(String host) {
    return 'Concluído ($host)';
  }

  @override
  String get statusPaused => 'Pausado';

  @override
  String get statusSkippedDuplicate => 'Ignorado (duplicado)';

  @override
  String get statusFailedDmca => 'DMCA / Removido';

  @override
  String get statusFailedBrowserRequired => 'Requer navegador/login';

  @override
  String get statusFailedRetryable => 'Falha (pode repetir)';

  @override
  String get statusCancelled => 'Cancelado';

  @override
  String get historySearchPlaceholder => 'Buscar no histórico de downloads...';

  @override
  String historyTotalCount(int count) {
    return 'Total: $count';
  }

  @override
  String get clearHistory => 'Limpar histórico';

  @override
  String get clearHistoryTooltip => 'Limpar todo o histórico';

  @override
  String get clearHistoryDialogTitle => 'Limpar todo o histórico';

  @override
  String get clearHistoryDialogMessage =>
      'Limpar todos os registros do histórico de downloads concluídos? (Os arquivos baixados no disco não serão excluídos)';

  @override
  String get emptyHistory => 'Ainda não há histórico de downloads concluídos.';

  @override
  String get fileExistsBadge => 'Arquivo existe';

  @override
  String get fileMovedOrDeletedBadge => 'Movido/Excluído';

  @override
  String get deleteHistoryTooltip => 'Excluir registro';

  @override
  String get batchDialogTitle => 'Download em lote';

  @override
  String batchDialogQuery(String query) {
    return 'Busca: \"$query\"';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: 'itens',
      one: 'item',
      zero: 'itens',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'páginas',
      one: 'página',
      zero: 'páginas',
    );
    return 'Resultados estimados: ~$items $_temp0 · $pages $_temp1';
  }

  @override
  String get batchStartPage => 'Página inicial';

  @override
  String get batchMaxPages => 'Máx. de páginas';

  @override
  String get batchMaxPagesHint => 'Todas';

  @override
  String get batchMaxPosts => 'Máx. de publicações';

  @override
  String get batchMaxPostsHint => 'Ilimitado';

  @override
  String get batchPerPage => 'Por página (1–100)';

  @override
  String get batchPageDelayMs => 'Intervalo entre páginas (ms)';

  @override
  String get batchOrganizeMode => 'Organização de pastas';

  @override
  String get batchSkipCompleted => 'Ignorar itens já concluídos';

  @override
  String get batchSkipUnsupported => 'Ignorar itens sem espelhos compatíveis';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Salvar em: $dir · Política de duplicados: $policy';
  }

  @override
  String get batchStartButton => 'Iniciar download em lote';

  @override
  String get batchEmptyQueryError => 'O termo de busca está vazio.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: insira um número inteiro ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: insira um número inteiro entre $min e $max.';
  }

  @override
  String get batchPhaseIdle => 'Em espera';

  @override
  String get batchPhaseCrawling => 'Coletando resultados da busca';

  @override
  String get batchPhaseDraining => 'Baixando em lote';

  @override
  String get batchPhaseCompleted => 'Lote concluído';

  @override
  String get batchPhaseCancelled => 'Lote cancelado';

  @override
  String get batchPhaseFailed => 'Erro no lote';

  @override
  String batchBannerTitle(String query) {
    return 'Lote: \"$query\"';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Erros de página ($count)';
  }

  @override
  String get batchStopCrawling => 'Parar coleta';

  @override
  String get batchCancelButton => 'Cancelar lote';

  @override
  String get batchCancelDialogTitle => 'Cancelar download em lote';

  @override
  String get batchCancelDialogMessage =>
      'Interromper a coleta de resultados e cancelar todos os downloads restantes deste lote?';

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
      other: 'publicações',
      one: 'publicação',
      zero: 'publicações',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'arquivos',
      one: 'arquivo',
      zero: 'arquivos',
    );
    return 'Páginas $fetched/$total · $posts $_temp0 / $files $_temp1 · $enqueued na fila';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Concluídos $completed · Ativos/Na fila $active · Ignorados $skipped · Falhas $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Cancelados $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Erros ao obter páginas do lote ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Página $page';
  }
}
