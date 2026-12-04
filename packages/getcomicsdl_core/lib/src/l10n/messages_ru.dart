import 'core_messages.dart';

const CoreMessages coreMessagesRu = _CoreMessagesRu();

final class _CoreMessagesRu extends CoreMessages {
  const _CoreMessagesRu();

  String _plural(int count, String one, String few, String many) {
    final n = count.abs() % 100;
    final n1 = n % 10;
    if (n > 10 && n < 20) return many;
    if (n1 > 1 && n1 < 5) return few;
    if (n1 == 1) return one;
    return many;
  }

  @override
  String get languageCode => 'ru';

  @override
  String get alreadyCompletedSkipped => 'Уже скачано (пропущено)';

  @override
  String mirrorRequiresBrowser(String hostDisplayName) =>
      '$hostDisplayName не поддерживает автоматическое скачивание (требуется браузер)';

  @override
  String get duplicateFileExistsSkipped =>
      'Пропущено, так как файл уже существует';

  @override
  String get notificationDownloadCompleteTitle => 'Загрузка завершена';

  @override
  String get noDownloadLinksAvailable => 'Нет доступных ссылок для скачивания';

  @override
  String get allMirrorsDmcaOrRemoved =>
      'Не удалось скачать ни с одного автозеркала из-за DMCA или удаления';

  @override
  String get onlyBrowserAuthMirrorsRemain =>
      'Остались только зеркала, требующие входа или проверки в браузере';

  @override
  String get notificationBatchEndedTitle => 'Пакетная загрузка завершена';

  @override
  String notificationBatchEndedBody(int completed, int failed, int skipped) =>
      'Успешно: $completed · Ошибки/DMCA: $failed · Пропущено: $skipped';

  @override
  String notificationCompletedCount(int count, String formattedBytes) =>
      'Завершено: $count ($formattedBytes)';

  @override
  String notificationSkippedCount(int count) =>
      'Пропущено (дубликаты): $count';

  @override
  String notificationFailedCount(int count) => 'Ошибки/DMCA: $count';

  @override
  String get notificationDownloadPartialFailTitle =>
      'Загрузки завершены (с ошибками)';

  @override
  String get batchPreparing => 'Подготовка пакетного поиска';

  @override
  String get batchNoPagesFetched =>
      'Не удалось загрузить ни одной страницы поиска.';

  @override
  String get batchWaitingDownloads =>
      'Ожидание завершения загрузок в очереди';

  @override
  String batchDryRunEstimate(int count) =>
      'Ожидается $count ${_plural(count, 'файл', 'файла', 'файлов')} для скачивания';

  @override
  String batchCrawlStopped(int enqueuedCount) =>
      'Поиск остановлен. В очереди: $enqueuedCount';

  @override
  String get batchCompleted => 'Пакетная загрузка завершена';

  @override
  String get batchCompletedWithPageErrors =>
      'Ошибки на некоторых страницах · Пакет завершён';

  @override
  String batchFailed(Object error) => 'Ошибка пакетной загрузки: $error';

  @override
  String get batchCancelled => 'Пакетная загрузка отменена.';

  @override
  String batchCancelFailed(Object error) =>
      'Не удалось отменить пакетную загрузку: $error';

  @override
  String batchEndFailed(Object error) =>
      'Не удалось завершить пакетную загрузку: $error';

  @override
  String batchCrawlingPage(int page) => 'Поиск на странице $page';

  @override
  String batchPageFailed(int page) => 'Не удалось загрузить страницу $page';

  @override
  String batchPageFailedAbort(int page) =>
      'Поиск прерван после ошибки загрузки страницы $page.';

  @override
  String batchPageNoResults(int page) =>
      'На странице $page нет результатов поиска.';

  @override
  String batchPageDone(int page) => 'Обработана страница $page';

  @override
  String batchDrainingStatus(int active, int paused) =>
      'Активно/в очереди: $active · На паузе: $paused';

  @override
  String get batchTaskStreamClosed =>
      'Поток задач загрузки неожиданно закрылся.';
}
