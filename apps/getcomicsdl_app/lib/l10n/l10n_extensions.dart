import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:getcomics_core/getcomics_core.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'app_localizations.dart';

/// Language selector options exposed in Settings.
enum AppLanguageOption {
  system,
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
  tr;

  String? get languageCode => switch (this) {
        AppLanguageOption.system => null,
        AppLanguageOption.en => 'en',
        AppLanguageOption.zh => 'zh',
        AppLanguageOption.zhHant => 'zh_Hant',
        AppLanguageOption.ja => 'ja',
        AppLanguageOption.ko => 'ko',
        AppLanguageOption.es => 'es',
        AppLanguageOption.fr => 'fr',
        AppLanguageOption.de => 'de',
        AppLanguageOption.pt => 'pt',
        AppLanguageOption.ru => 'ru',
        AppLanguageOption.it => 'it',
        AppLanguageOption.pl => 'pl',
        AppLanguageOption.tr => 'tr',
      };

  static AppLanguageOption fromLanguageCode(String? code) {
    final norm = code?.trim().toLowerCase().replaceAll('-', '_') ?? '';
    if (norm.isEmpty) return AppLanguageOption.system;
    if (norm.startsWith('zh')) {
      if (norm.contains('hant') ||
          norm.contains('_tw') ||
          norm.contains('_hk') ||
          norm.contains('_mo')) {
        return AppLanguageOption.zhHant;
      }
      return AppLanguageOption.zh;
    }
    if (norm.startsWith('en')) return AppLanguageOption.en;
    if (norm.startsWith('ja')) return AppLanguageOption.ja;
    if (norm.startsWith('ko')) return AppLanguageOption.ko;
    if (norm.startsWith('es')) return AppLanguageOption.es;
    if (norm.startsWith('fr')) return AppLanguageOption.fr;
    if (norm.startsWith('de')) return AppLanguageOption.de;
    if (norm.startsWith('pt')) return AppLanguageOption.pt;
    if (norm.startsWith('ru')) return AppLanguageOption.ru;
    if (norm.startsWith('it')) return AppLanguageOption.it;
    if (norm.startsWith('pl')) return AppLanguageOption.pl;
    if (norm.startsWith('tr')) return AppLanguageOption.tr;
    return AppLanguageOption.system;
  }

  String localizedName(AppLocalizations l10n) => switch (this) {
        AppLanguageOption.system => l10n.languageSystem,
        AppLanguageOption.en => 'English',
        AppLanguageOption.zh => '中文 (简体)',
        AppLanguageOption.zhHant => '中文 (繁體)',
        AppLanguageOption.ja => '日本語',
        AppLanguageOption.ko => '한국어',
        AppLanguageOption.es => 'Español',
        AppLanguageOption.fr => 'Français',
        AppLanguageOption.de => 'Deutsch',
        AppLanguageOption.pt => 'Português (Brasil)',
        AppLanguageOption.ru => 'Русский',
        AppLanguageOption.it => 'Italiano',
        AppLanguageOption.pl => 'Polski',
        AppLanguageOption.tr => 'Türkçe',
      };
}

/// Converts stored [AppSettings.languageCode] into an explicit [Locale]
/// override, or `null` when following the OS language.
Locale? resolveOverrideLocale(String? languageCode) {
  final option = AppLanguageOption.fromLanguageCode(languageCode);
  return switch (option) {
    AppLanguageOption.system => null,
    AppLanguageOption.zhHant =>
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    _ => Locale(option.languageCode!),
  };
}

/// Resolves the OS locale list to the first matching supported language,
/// falling back to English (`en`) when none match.
Locale appLocaleListResolutionCallback(
  List<Locale>? locales,
  Iterable<Locale> supportedLocales,
) {
  for (final loc in locales ?? const <Locale>[]) {
    if (loc.languageCode == 'zh') {
      final isHant = loc.scriptCode?.toLowerCase() == 'hant' ||
          const {'TW', 'HK', 'MO'}.contains(loc.countryCode?.toUpperCase());
      return isHant
          ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
          : const Locale('zh');
    }
    for (final supported in supportedLocales) {
      if (supported.languageCode == loc.languageCode) {
        return supported;
      }
    }
  }
  return const Locale('en');
}

/// Localization delegates matching `material_ui` and `cupertino_ui` packages
/// used in the desktop shells alongside [AppLocalizations].
const List<LocalizationsDelegate<dynamic>> baseAppLocalizationDelegates = [
  AppLocalizations.delegate,
  material.GlobalMaterialLocalizations.delegate,
  cupertino.GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension FolderOrganizeModeL10n on FolderOrganizeMode {
  String localizedName(AppLocalizations l10n) => switch (this) {
        FolderOrganizeMode.flat => l10n.organizeFlat,
        FolderOrganizeMode.byQuery => l10n.organizeByQuery,
        FolderOrganizeMode.byPost => l10n.organizeByPost,
        FolderOrganizeMode.byQueryAndPost => l10n.organizeByQueryAndPost,
      };
}

extension DuplicatePolicyL10n on DuplicatePolicy {
  String localizedName(AppLocalizations l10n) => switch (this) {
        DuplicatePolicy.skip => l10n.duplicateSkip,
        DuplicatePolicy.overwrite => l10n.duplicateOverwrite,
        DuplicatePolicy.rename => l10n.duplicateRename,
      };
}

extension NotificationModeL10n on NotificationMode {
  String localizedName(AppLocalizations l10n) => switch (this) {
        NotificationMode.batchSummary => l10n.notificationBatchSummary,
        NotificationMode.perFile => l10n.notificationPerFile,
        NotificationMode.off => l10n.notificationOff,
      };
}
