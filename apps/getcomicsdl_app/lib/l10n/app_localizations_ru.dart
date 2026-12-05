// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get navSearchQueue => 'Поиск и очередь';

  @override
  String get navSearchQueueShort => 'Поиск/очередь';

  @override
  String get navHistory => 'История загрузок';

  @override
  String get navHistoryShort => 'История';

  @override
  String get navSettings => 'Настройки';

  @override
  String get sidebarLibrary => 'Библиотека';

  @override
  String get macosNativeUi => 'macOS Native UI';

  @override
  String get searchComicsPlaceholder => 'Поиск комиксов';

  @override
  String get searchTitleOrKeywordPlaceholder => 'Название или ключевое слово';

  @override
  String get clearSearchTooltip => 'Очистить поиск';

  @override
  String get searchButton => 'Найти';

  @override
  String get initializingMessage =>
      'Инициализация хранилища и очереди загрузок...';

  @override
  String initializationError(String error) {
    return 'Ошибка инициализации: $error';
  }

  @override
  String get openFolderAction => 'Открыть папку';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get softwareUpdates => 'Обновления приложения';

  @override
  String get autoCheckUpdates => 'Автоматически проверять обновления';

  @override
  String get autoDownloadUpdates => 'Автоматически скачивать обновления';

  @override
  String get checkUpdatesNow => 'Проверить обновления сейчас';

  @override
  String get upToDate => 'Установлена последняя версия.';

  @override
  String get updatesUnavailable =>
      'Обновления из приложения доступны в сборках релиза.';

  @override
  String get updateSettingsError =>
      'Не удалось открыть службу обновлений. Попробуйте ещё раз.';

  @override
  String get installAndRestart => 'Установить и перезапустить';

  @override
  String get appUpdateFailed =>
      'Не удалось обновить приложение. Проверьте права на запись в папку AppImage и повторите попытку.';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get delete => 'Удалить';

  @override
  String get refresh => 'Обновить';

  @override
  String get settingsLanguageSection => 'Язык';

  @override
  String get settingsAppLanguageTitle => 'Язык приложения';

  @override
  String get settingsAppLanguageSubtitle =>
      'При первом запуске используется язык ОС (если не поддерживается — английский)';

  @override
  String get languageSystem => 'Системный по умолчанию';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get settingsUiStyleSection =>
      'Стиль интерфейса (нативная тема платформы)';

  @override
  String get settingsDesktopToolkitTitle => 'Десктопный UI-инструментарий';

  @override
  String get settingsDesktopToolkitSubtitle =>
      'Мгновенное переключение между стилями macOS (Cupertino Native), Windows (Fluent UI) и Linux (Yaru)';

  @override
  String get settingsStorageSection => 'Путь сохранения и организация файлов';

  @override
  String get settingsDefaultFolder => 'Папка загрузок по умолчанию';

  @override
  String get settingsChooseFolder => 'Выбрать папку';

  @override
  String get settingsSelectThisFolder => 'Выбрать эту папку';

  @override
  String get settingsFolderOrganizeRule => 'Правило организации папок';

  @override
  String get settingsDuplicatePolicy => 'Обработка дубликатов файлов';

  @override
  String get organizeFlat => 'Одна папка';

  @override
  String get organizeByQuery => 'По запросу';

  @override
  String get organizeByPost => 'По посту';

  @override
  String get organizeByQueryAndPost => 'По запросу / посту';

  @override
  String get duplicateSkip => 'Пропустить';

  @override
  String get duplicateOverwrite => 'Перезаписать';

  @override
  String get duplicateRename => 'Переименовать с номером';

  @override
  String get settingsMultiConnSection =>
      'Высокоскоростная многопоточная загрузка';

  @override
  String settingsMaxConcurrentFiles(int count) {
    return 'Одновременных загрузок файлов: $count';
  }

  @override
  String settingsSegmentsPerFile(int count) {
    return 'Подключений (потоков) на файл: $count';
  }

  @override
  String get settingsSegmentsSubtitle =>
      'Загрузка параллельными сегментами при поддержке сервером Range 206 (автопереключение на 1 поток при HTTP 429)';

  @override
  String settingsMinSegmentedMb(int mb) {
    return 'Минимальный размер файла для сегментной загрузки: $mb MB';
  }

  @override
  String get settingsAutoResumeOnStartup =>
      'Автоматически возобновлять прерванные загрузки при запуске';

  @override
  String get settingsNotificationSection => 'Уведомления о завершении загрузки';

  @override
  String get settingsNotificationMode => 'Режим уведомлений';

  @override
  String get notificationBatchSummary => 'Сводка по завершении очереди';

  @override
  String get notificationPerFile => 'Для каждого завершённого файла';

  @override
  String get notificationOff => 'Выключено';

  @override
  String get settingsNotifyOnFailure => 'Включать ошибки и DMCA в уведомления';

  @override
  String get settingsNotifyOnlyBackground =>
      'Системное уведомление только в фоне (баннер при активном окне)';

  @override
  String get settingsNotificationSound => 'Воспроизводить звук уведомления';

  @override
  String get settingsSendTestNotification => 'Отправить тестовое уведомление';

  @override
  String get testNotificationTitle => 'Тестовое уведомление GetComicsDL';

  @override
  String get testNotificationBody =>
      'Системные уведомления о завершении загрузки работают корректно.';

  @override
  String get settingsMirrorPrioritySection =>
      'Приоритет зеркал (перетащите для изменения порядка)';

  @override
  String get searchFieldPlaceholder =>
      'Ключевые слова (напр., Batman, Spider-Man, Saga)';

  @override
  String get searchToolbarPlaceholder => 'Поиск (Batman, Saga...)';

  @override
  String organizeDropdownLabel(String mode) {
    return 'Папки: $mode';
  }

  @override
  String get organizeToolbarLabel => 'Папки';

  @override
  String organizeToolbarTooltip(String mode) {
    return 'Организация папок: $mode';
  }

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get deselectAll => 'Снять выбор';

  @override
  String get selectAllTooltip => 'Выбрать все загруженные элементы';

  @override
  String get deselectAllTooltip => 'Снять выделение со всех элементов';

  @override
  String resultsCountSummary(int total, int loaded) {
    return 'Показано $loaded из $total';
  }

  @override
  String downloadSelectedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'файлов',
      many: 'файлов',
      few: 'файла',
      one: 'файл',
    );
    return 'Скачать выбранные ($count $_temp0)';
  }

  @override
  String get downloadSelectedLabel => 'Скачать выбранные';

  @override
  String downloadSelectedTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'файлов',
      many: 'файлов',
      few: 'файла',
      one: 'файл',
    );
    return 'Скачать выбранные ($count $_temp0)';
  }

  @override
  String get batchDownload => 'Пакетная загрузка';

  @override
  String get batchRunning => 'Пакет выполняется';

  @override
  String get batchDownloadTooltip =>
      'Автоматически скачать все страницы результатов по текущему поисковому запросу';

  @override
  String get enqueuedBannerTitle => 'Добавлено в очередь загрузок';

  @override
  String enqueuedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В очередь загрузок добавлено $count файлов.',
      many: 'В очередь загрузок добавлено $count файлов.',
      few: 'В очередь загрузок добавлено $count файла.',
      one: 'В очередь загрузок добавлен $count файл.',
    );
    return '$_temp0';
  }

  @override
  String get batchErrorBannerTitle => 'Ошибка пакетной загрузки';

  @override
  String get emptySearchHintToolbar =>
      'Введите ключевые слова в строку поиска на панели инструментов (⌘F), чтобы найти комиксы.';

  @override
  String get emptySearchHintDefault =>
      'Введите ключевые слова в строку поиска выше, чтобы найти комиксы.';

  @override
  String noSearchResults(String query) {
    return 'По запросу «$query» ничего не найдено.';
  }

  @override
  String loadMorePages(int page, int totalPages) {
    return 'Загрузить ещё (стр. $page/$totalPages)';
  }

  @override
  String searchErrorMessage(String error) {
    return 'Ошибка при поиске: $error';
  }

  @override
  String loadMoreErrorMessage(String error) {
    return 'Не удалось загрузить следующие страницы: $error';
  }

  @override
  String selectedFilesSubtitle(int count, String organizeMode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count файлов',
      many: 'Выбрано $count файлов',
      few: 'Выбрано $count файла',
      one: 'Выбран $count файл',
    );
    return '$_temp0 · $organizeMode';
  }

  @override
  String get searchingStatus => 'Поиск...';

  @override
  String get openPostInBrowserTooltip => 'Открыть пост в браузере';

  @override
  String fileCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'файлов',
      many: 'файлов',
      few: 'файла',
      one: 'файл',
    );
    return '$count $_temp0';
  }

  @override
  String get downloadCompletedBadge => 'Скачано';

  @override
  String partialCompletedBadge(int completed, int total) {
    return 'Частично ($completed/$total)';
  }

  @override
  String get noSupportedMirrorsBadge => 'Нет автозеркал (нужен браузер/вход)';

  @override
  String get collapseFilesTooltip => 'Свернуть список файлов';

  @override
  String get expandFilesTooltip => 'Развернуть для выбора отдельных файлов';

  @override
  String get itemCompletedBadge => 'Завершено';

  @override
  String downloadQueueTitle(int count) {
    return 'Очередь загрузок ($count)';
  }

  @override
  String retryAllFailedTooltip(int count) {
    return 'Повторить все неудачные ($count)';
  }

  @override
  String get retryAllFailedBannerTitle => 'Повтор неудачных загрузок';

  @override
  String retryAllFailedBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В очередь повторно добавлено $count элементов.',
      many: 'В очередь повторно добавлено $count элементов.',
      few: 'В очередь повторно добавлено $count элемента.',
      one: 'В очередь повторно добавлен $count элемент.',
    );
    return '$_temp0';
  }

  @override
  String get pauseAllTooltip => 'Приостановить все';

  @override
  String get resumeAllTooltip => 'Возобновить все';

  @override
  String get cancelAllActiveTooltip => 'Отменить все активные и ожидающие';

  @override
  String get cancelAllDialogTitle => 'Отменить всю очередь загрузок';

  @override
  String cancelAllDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'активных или ожидающих элементов',
      many: 'активных или ожидающих элементов',
      few: 'активных или ожидающих элемента',
      one: 'активный или ожидающий элемент',
    );
    return 'Отменить $count $_temp0?';
  }

  @override
  String get cancelAllConfirm => 'Отменить все';

  @override
  String get clearCompletedTooltip =>
      'Очистить завершённые/пропущенные/отменённые';

  @override
  String queueProgressSummary(int done, int total) {
    return 'Обработано $done / $total';
  }

  @override
  String get filterAll => 'Все';

  @override
  String filterActive(int count) {
    return 'Активные ($count)';
  }

  @override
  String get filterQueuedPaused => 'Очередь/пауза';

  @override
  String get filterCompleted => 'Завершённые';

  @override
  String filterFailed(int count) {
    return 'Ошибки/DMCA ($count)';
  }

  @override
  String get emptyQueueForFilter => 'Нет загрузок с таким статусом.';

  @override
  String get pauseAction => 'Пауза';

  @override
  String get resumeAction => 'Возобновить';

  @override
  String get cancelAction => 'Отменить';

  @override
  String get failureDetailsAction => 'Детали ошибки';

  @override
  String get browserAction => 'Браузер';

  @override
  String get retryAction => 'Повторить';

  @override
  String failureDetailsTitle(String itemLabel) {
    return 'Попытки по зеркалам — $itemLabel';
  }

  @override
  String get openPostBrowserAction => 'Открыть пост в браузере';

  @override
  String etaSeconds(int seconds) {
    return 'осталось $seconds с';
  }

  @override
  String etaMinutesSeconds(int minutes, int seconds) {
    return 'осталось $minutes мин $seconds с';
  }

  @override
  String etaHoursMinutes(int hours, int minutes) {
    return 'осталось $hours ч $minutes мин';
  }

  @override
  String get statusQueued => 'В очереди';

  @override
  String statusResolving(String host) {
    return 'Получение ссылки ($host)';
  }

  @override
  String get statusDownloadingFallback => 'Загрузка';

  @override
  String statusDownloadingSegmented(String host, int threads) {
    String _temp0 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: 'потоков',
      many: 'потоков',
      few: 'потока',
      one: 'поток',
    );
    return '$host · $threads $_temp0';
  }

  @override
  String statusDownloadingSingle(String host) {
    return '$host · 1 поток';
  }

  @override
  String statusCompleted(String host) {
    return 'Завершено ($host)';
  }

  @override
  String get statusPaused => 'На паузе';

  @override
  String get statusSkippedDuplicate => 'Пропущено (дубликат)';

  @override
  String get statusFailedDmca => 'DMCA / удалено';

  @override
  String get statusFailedBrowserRequired => 'Нужен вход в браузере';

  @override
  String get statusFailedRetryable => 'Сбой (можно повторить)';

  @override
  String get statusCancelled => 'Отменено';

  @override
  String get historySearchPlaceholder => 'Поиск по истории загрузок...';

  @override
  String historyTotalCount(int count) {
    return 'Всего: $count';
  }

  @override
  String get clearHistory => 'Очистить историю';

  @override
  String get clearHistoryTooltip => 'Очистить всю историю';

  @override
  String get clearHistoryDialogTitle => 'Очистить всю историю';

  @override
  String get clearHistoryDialogMessage =>
      'Удалить все записи о завершённых загрузках? (Скачанные файлы на диске удалены не будут)';

  @override
  String get emptyHistory => 'История завершённых загрузок пока пуста.';

  @override
  String get fileExistsBadge => 'Файл на диске';

  @override
  String get fileMovedOrDeletedBadge => 'Перемещён/удалён';

  @override
  String get deleteHistoryTooltip => 'Удалить запись';

  @override
  String get batchDialogTitle => 'Пакетная загрузка';

  @override
  String batchDialogQuery(String query) {
    return 'Запрос: «$query»';
  }

  @override
  String batchDialogEstimate(int items, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'страниц',
      many: 'страниц',
      few: 'страницы',
      one: 'страница',
    );
    return 'Ожидается результатов: ~$items · $pages $_temp0';
  }

  @override
  String get batchStartPage => 'Начальная страница';

  @override
  String get batchMaxPages => 'Макс. страниц';

  @override
  String get batchMaxPagesHint => 'Все';

  @override
  String get batchMaxPosts => 'Макс. постов';

  @override
  String get batchMaxPostsHint => 'Без ограничений';

  @override
  String get batchPerPage => 'На странице (1–100)';

  @override
  String get batchPageDelayMs => 'Задержка между страницами (ms)';

  @override
  String get batchOrganizeMode => 'Организация папок';

  @override
  String get batchSkipCompleted => 'Пропускать уже скачанные элементы';

  @override
  String get batchSkipUnsupported =>
      'Пропускать элементы без поддерживаемых зеркал';

  @override
  String batchSaveLocationSummary(String dir, String policy) {
    return 'Папка: $dir · Дубликаты: $policy';
  }

  @override
  String get batchStartButton => 'Запустить пакетную загрузку';

  @override
  String get batchEmptyQueryError => 'Поисковый запрос пуст.';

  @override
  String batchRangeMinError(String label, int min) {
    return '$label: введите целое число ≥ $min.';
  }

  @override
  String batchRangeMinMaxError(String label, int min, int max) {
    return '$label: введите целое число от $min до $max.';
  }

  @override
  String get batchPhaseIdle => 'Ожидание';

  @override
  String get batchPhaseCrawling => 'Сбор результатов поиска';

  @override
  String get batchPhaseDraining => 'Пакетная загрузка';

  @override
  String get batchPhaseCompleted => 'Пакет завершён';

  @override
  String get batchPhaseCancelled => 'Пакет отменён';

  @override
  String get batchPhaseFailed => 'Ошибка пакета';

  @override
  String batchBannerTitle(String query) {
    return 'Пакет: «$query»';
  }

  @override
  String batchPageErrorsButton(int count) {
    return 'Ошибки страниц ($count)';
  }

  @override
  String get batchStopCrawling => 'Остановить сбор';

  @override
  String get batchCancelButton => 'Отменить пакет';

  @override
  String get batchCancelDialogTitle => 'Отменить пакетную загрузку';

  @override
  String get batchCancelDialogMessage =>
      'Остановить сбор результатов поиска и отменить все оставшиеся загрузки в этом пакете?';

  @override
  String get batchCancelConfirm => 'Отменить пакет';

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
      other: 'постов',
      many: 'постов',
      few: 'поста',
      one: 'пост',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: 'файлов',
      many: 'файлов',
      few: 'файла',
      one: 'файл',
    );
    return 'Стр. $fetched/$total · Найдено: $posts $_temp0 / $files $_temp1 · В очереди: $enqueued';
  }

  @override
  String batchDownloadSummary(
    int completed,
    int active,
    int skipped,
    int failed,
  ) {
    return 'Готово: $completed · Активно/в очереди: $active · Пропущено: $skipped · Ошибки: $failed';
  }

  @override
  String batchCancelledCountSuffix(int cancelled) {
    return ' · Отменено: $cancelled';
  }

  @override
  String batchPageErrorsDialogTitle(int count) {
    return 'Ошибки загрузки страниц пакета ($count)';
  }

  @override
  String batchPageErrorLine(int page) {
    return 'Страница $page';
  }
}
