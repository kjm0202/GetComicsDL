import 'package:getcomics_core/getcomics_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppSettings.languageCode', () {
    test('defaults to null and round-trips through JSON and copyWith', () {
      const initial = AppSettings(downloadDirectory: '/tmp/comics');
      expect(initial.languageCode, isNull);
      expect(initial.toJson()['languageCode'], isNull);

      final parsedNull = AppSettings.fromJson(
        initial.toJson(),
        fallbackDownloadDir: '/tmp/fallback',
      );
      expect(parsedNull.languageCode, isNull);

      final koSettings = initial.copyWith(languageCode: 'ko');
      expect(koSettings.languageCode, 'ko');
      final parsedKo = AppSettings.fromJson(
        koSettings.toJson(),
        fallbackDownloadDir: '/tmp/fallback',
      );
      expect(parsedKo.languageCode, 'ko');

      final zhHantSettings = koSettings.copyWith(languageCode: 'zh_Hant');
      expect(zhHantSettings.languageCode, 'zh_Hant');
      final parsedZhHant = AppSettings.fromJson(
        zhHantSettings.toJson(),
        fallbackDownloadDir: '/tmp/fallback',
      );
      expect(parsedZhHant.languageCode, 'zh_Hant');

      final cleared = zhHantSettings.copyWith(clearLanguageCode: true);
      expect(cleared.languageCode, isNull);

      final blankJson = AppSettings.fromJson(
        const {'languageCode': '   '},
        fallbackDownloadDir: '/tmp/fallback',
      );
      expect(blankJson.languageCode, isNull);
    });
  });

  group('CoreMessages.resolve', () {
    test('prefers explicit languageCode over systemLocale', () {
      expect(
        CoreMessages.resolve('ko', systemLocale: 'en_US').languageCode,
        'ko',
      );
      expect(
        CoreMessages.resolve('en', systemLocale: 'ko_KR').languageCode,
        'en',
      );
      expect(
        CoreMessages.resolve('zh_Hant', systemLocale: 'zh_CN').languageCode,
        'zh_Hant',
      );
    });

    test('resolves all 13 supported languages from OS locale', () {
      const cases = <String, String>{
        'en_US': 'en',
        'zh_CN': 'zh',
        'zh_Hans_CN': 'zh',
        'zh_TW': 'zh_Hant',
        'zh_HK': 'zh_Hant',
        'zh_Hant_TW': 'zh_Hant',
        'ja_JP': 'ja',
        'ko_KR': 'ko',
        'ko-Kore-KR': 'ko',
        'es_ES': 'es',
        'fr_FR': 'fr',
        'de_DE': 'de',
        'pt_BR': 'pt',
        'pt_PT': 'pt',
        'ru_RU': 'ru',
        'it_IT': 'it',
        'pl_PL': 'pl',
        'tr_TR': 'tr',
      };

      for (final entry in cases.entries) {
        final resolved = CoreMessages.resolve(null, systemLocale: entry.key);
        expect(
          resolved.languageCode,
          entry.value,
          reason: 'OS locale ${entry.key} should resolve to ${entry.value}',
        );
      }
    });

    test('falls back to English for unsupported OS locales', () {
      for (final unsupported in const ['nl_NL', 'sv_SE', 'ar_SA']) {
        final msg = CoreMessages.resolve(null, systemLocale: unsupported);
        expect(msg.languageCode, 'en');
        expect(msg.isKorean, isFalse);
        expect(msg.notificationDownloadCompleteTitle, 'Download Complete');
        expect(msg.batchCompleted, 'Batch completed');
      }
    });

    test('every CoreMessages catalog provides non-empty strings', () {
      expect(CoreMessages.all.length, 13);
      for (final msg in CoreMessages.all) {
        final samples = [
          msg.languageCode,
          msg.alreadyCompletedSkipped,
          msg.mirrorRequiresBrowser('Mega'),
          msg.duplicateFileExistsSkipped,
          msg.notificationDownloadCompleteTitle,
          msg.noDownloadLinksAvailable,
          msg.allMirrorsDmcaOrRemoved,
          msg.onlyBrowserAuthMirrorsRemain,
          msg.notificationBatchEndedTitle,
          msg.notificationBatchEndedBody(1, 2, 3),
          msg.notificationCompletedCount(2, '10 MB'),
          msg.notificationSkippedCount(1),
          msg.notificationFailedCount(1),
          msg.notificationDownloadPartialFailTitle,
          msg.batchPreparing,
          msg.batchNoPagesFetched,
          msg.batchWaitingDownloads,
          msg.batchDryRunEstimate(5),
          msg.batchCrawlStopped(4),
          msg.batchCompleted,
          msg.batchCompletedWithPageErrors,
          msg.batchFailed('err'),
          msg.batchCancelled,
          msg.batchCancelFailed('err'),
          msg.batchEndFailed('err'),
          msg.batchCrawlingPage(1),
          msg.batchPageFailed(1),
          msg.batchPageFailedAbort(1),
          msg.batchPageNoResults(1),
          msg.batchPageDone(1),
          msg.batchDrainingStatus(2, 1),
          msg.batchTaskStreamClosed,
        ];
        for (final s in samples) {
          expect(s.trim(), isNotEmpty, reason: 'Empty string in ${msg.languageCode}');
        }
      }
    });
  });
}
