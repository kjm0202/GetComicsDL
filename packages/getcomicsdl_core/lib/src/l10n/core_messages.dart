import 'dart:io';

import 'messages_de.dart';
import 'messages_en.dart';
import 'messages_es.dart';
import 'messages_fr.dart';
import 'messages_it.dart';
import 'messages_ja.dart';
import 'messages_ko.dart';
import 'messages_pl.dart';
import 'messages_pt.dart';
import 'messages_ru.dart';
import 'messages_tr.dart';
import 'messages_zh.dart';
import 'messages_zh_hant.dart';

/// Pure-Dart localized message catalog for `getcomics_core`.
abstract base class CoreMessages {
  const CoreMessages();

  static const CoreMessages en = coreMessagesEn;
  static const CoreMessages ko = coreMessagesKo;
  static const CoreMessages zh = coreMessagesZh;
  static const CoreMessages zhHant = coreMessagesZhHant;
  static const CoreMessages ja = coreMessagesJa;
  static const CoreMessages es = coreMessagesEs;
  static const CoreMessages fr = coreMessagesFr;
  static const CoreMessages de = coreMessagesDe;
  static const CoreMessages pt = coreMessagesPt;
  static const CoreMessages ru = coreMessagesRu;
  static const CoreMessages it = coreMessagesIt;
  static const CoreMessages pl = coreMessagesPl;
  static const CoreMessages tr = coreMessagesTr;

  /// All supported [CoreMessages] catalogs.
  static const List<CoreMessages> all = [
    en,
    zh,
    zhHant,
    ja,
    ko,
    es,
    fr,
    de,
    pt,
    ru,
    it,
    pl,
    tr,
  ];

  String get languageCode;

  bool get isKorean => languageCode == 'ko';

  /// Resolves [CoreMessages] from [preferredLanguageCode] or `null`/empty to
  /// follow [systemLocale] / `Platform.localeName`, falling back to English.
  static CoreMessages resolve(
    String? preferredLanguageCode, {
    String? systemLocale,
  }) {
    final fromPref = _matchLocaleTag(preferredLanguageCode);
    if (fromPref != null) return fromPref;

    final fromSystem = _matchLocaleTag(systemLocale ?? Platform.localeName);
    if (fromSystem != null) return fromSystem;

    return en;
  }

  static CoreMessages? _matchLocaleTag(String? raw) {
    final norm = raw?.trim().toLowerCase().replaceAll('-', '_') ?? '';
    if (norm.isEmpty) return null;
    if (norm.startsWith('zh')) {
      if (norm.contains('hant') ||
          norm.contains('_tw') ||
          norm.contains('_hk') ||
          norm.contains('_mo')) {
        return zhHant;
      }
      return zh;
    }
    if (norm.startsWith('ko')) return ko;
    if (norm.startsWith('en')) return en;
    if (norm.startsWith('ja')) return ja;
    if (norm.startsWith('es')) return es;
    if (norm.startsWith('fr')) return fr;
    if (norm.startsWith('de')) return de;
    if (norm.startsWith('pt')) return pt;
    if (norm.startsWith('ru')) return ru;
    if (norm.startsWith('it')) return it;
    if (norm.startsWith('pl')) return pl;
    if (norm.startsWith('tr')) return tr;
    return null;
  }

  String get alreadyCompletedSkipped;
  String mirrorRequiresBrowser(String hostDisplayName);
  String get duplicateFileExistsSkipped;
  String get notificationDownloadCompleteTitle;
  String get noDownloadLinksAvailable;
  String get allMirrorsDmcaOrRemoved;
  String get onlyBrowserAuthMirrorsRemain;
  String get notificationBatchEndedTitle;
  String notificationBatchEndedBody(int completed, int failed, int skipped);
  String notificationCompletedCount(int count, String formattedBytes);
  String notificationSkippedCount(int count);
  String notificationFailedCount(int count);
  String get notificationDownloadPartialFailTitle;
  String get batchPreparing;
  String get batchNoPagesFetched;
  String get batchWaitingDownloads;
  String batchDryRunEstimate(int count);
  String batchCrawlStopped(int enqueuedCount);
  String get batchCompleted;
  String get batchCompletedWithPageErrors;
  String batchFailed(Object error);
  String get batchCancelled;
  String batchCancelFailed(Object error);
  String batchEndFailed(Object error);
  String batchCrawlingPage(int page);
  String batchPageFailed(int page);
  String batchPageFailedAbort(int page);
  String batchPageNoResults(int page);
  String batchPageDone(int page);
  String batchDrainingStatus(int active, int paused);
  String get batchTaskStreamClosed;
}
