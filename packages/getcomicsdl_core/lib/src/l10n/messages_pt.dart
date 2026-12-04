import 'core_messages.dart';

const CoreMessages coreMessagesPt = _CoreMessagesPt();

final class _CoreMessagesPt extends CoreMessages {
  const _CoreMessagesPt();

  @override
  String get languageCode => 'pt';

  @override
  String get alreadyCompletedSkipped => 'Já baixado (ignorado)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName não oferece suporte a download automático (requer navegador)';

  @override
  String get duplicateFileExistsSkipped =>
      'Ignorado porque o arquivo já existe';

  @override
  String get notificationDownloadCompleteTitle => 'Download concluído';

  @override
  String get noDownloadLinksAvailable => 'Nenhum link de download disponível';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Não foi possível baixar de nenhum espelho automático devido a DMCA ou remoção';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Restam apenas espelhos que exigem login ou verificação no navegador';

  @override
  String get notificationBatchEndedTitle => 'Lote de downloads finalizado';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Concluídos: $completed · Falhas/DMCA: $failed · Ignorados: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      count == 1
      ? '$count concluído ($formattedBytes)'
      : '$count concluídos ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) => count == 1
      ? '$count ignorado (duplicado)'
      : '$count ignorados (duplicados)';

  @override
  String notificationFailedCount(int count) =>
      count == 1 ? '$count falha/DMCA' : '$count falhas/DMCA';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Downloads concluídos (com falhas)';

  @override
  String get batchPreparing => 'Preparando busca em lote';

  @override
  String get batchNoPagesFetched =>
      'Não foi possível obter nenhuma página de busca.';

  @override
  String get batchWaitingDownloads =>
      'Aguardando a conclusão dos downloads na fila';

  @override
  String batchDryRunEstimate(int count) => count == 1
      ? 'Estimativa de $count arquivo para download'
      : 'Estimativa de $count arquivos para download';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Busca interrompida. $enqueuedCount na fila';

  @override
  String get batchCompleted => 'Lote concluído';

  @override
  String get batchCompletedWithPageErrors =>
      'Algumas páginas falharam · Lote finalizado';

  @override
  String batchFailed(Object error) => 'Falha no lote: $error';

  @override
  String get batchCancelled => 'Download em lote cancelado.';

  @override
  String batchCancelFailed(Object error) => 'Falha ao cancelar o lote: $error';

  @override
  String batchEndFailed(Object error) => 'Falha ao finalizar o lote: $error';

  @override
  String batchCrawlingPage(int page) => 'Buscando página $page';

  @override
  String batchPageFailed(int page) => 'Falha ao obter a página $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Busca interrompida após falha ao obter a página $page.';

  @override
  String batchPageNoResults(int page) =>
      'Nenhum resultado encontrado na página $page.';

  @override
  String batchPageDone(int page) => 'Página $page processada';

  @override
  String batchDrainingStatus(int active, int paused) =>
      '$active ${active == 1 ? 'ativo/na fila' : 'ativos/na fila'} · '
      '$paused ${paused == 1 ? 'pausado' : 'pausados'}';

  @override
  String get batchTaskStreamClosed =>
      'O fluxo de tarefas de download foi encerrado inesperadamente.';
}
