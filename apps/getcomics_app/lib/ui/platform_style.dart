import 'dart:io';

import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' as material;

/// Supported native desktop UI styles.
enum UiStyle {
  macos,
  windows,
  linux;

  String get displayName => switch (this) {
    UiStyle.macos => 'macOS (Cupertino Native)',
    UiStyle.windows => 'Windows (Fluent UI)',
    UiStyle.linux => 'Linux (Yaru)',
  };

  static UiStyle detectDefault() {
    if (kDebugMode) {
      const override = String.fromEnvironment('UI_STYLE');
      switch (override.toLowerCase()) {
        case 'macos':
          return UiStyle.macos;
        case 'windows':
          return UiStyle.windows;
        case 'linux':
          return UiStyle.linux;
      }
    }
    if (Platform.isWindows) return UiStyle.windows;
    if (Platform.isLinux) return UiStyle.linux;
    return UiStyle.macos;
  }
}

class UiStyleNotifier extends Notifier<UiStyle> {
  @override
  UiStyle build() => UiStyle.detectDefault();

  void setStyle(UiStyle style) {
    if (!kDebugMode) return;
    state = style;
  }

  void resetToSystem() {
    state = UiStyle.detectDefault();
  }
}

final uiStyleProvider = NotifierProvider<UiStyleNotifier, UiStyle>(
  UiStyleNotifier.new,
);

/// Inherited scope exposing the active [UiStyle] without requiring Riverpod
/// inside leaf adaptive widgets.
class UiStyleScope extends InheritedWidget {
  const UiStyleScope({super.key, required this.style, required super.child});

  final UiStyle style;

  static UiStyle of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UiStyleScope>();
    return scope?.style ?? UiStyle.detectDefault();
  }

  @override
  bool updateShouldNotify(UiStyleScope oldWidget) => style != oldWidget.style;
}

/// Platform-safe color tokens derived from FluentTheme, CupertinoTheme, or Yaru Theme.
class AdaptivePalette {
  const AdaptivePalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.divider,
    required this.error,
    required this.success,
    required this.warning,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color divider;
  final Color error;
  final Color success;
  final Color warning;

  factory AdaptivePalette.of(BuildContext context) {
    final style = UiStyleScope.of(context);
    switch (style) {
      case UiStyle.windows:
        final theme = fluent.FluentTheme.maybeOf(context);
        final isDark =
            theme?.brightness == Brightness.dark ||
            MediaQuery.platformBrightnessOf(context) == Brightness.dark;
        final accent =
            theme?.accentColor.defaultBrushFor(
              isDark ? Brightness.dark : Brightness.light,
            ) ??
            (isDark ? const Color(0xFF60CDFF) : const Color(0xFF0067C0));
        return AdaptivePalette(
          isDark: isDark,
          background:
              theme?.scaffoldBackgroundColor ??
              (isDark ? const Color(0xFF202020) : const Color(0xFFF3F3F3)),
          surface:
              theme?.cardColor ??
              (isDark ? const Color(0xFF2B2B2B) : const Color(0xFFFFFFFF)),
          surfaceVariant: isDark
              ? const Color(0xFF333333)
              : const Color(0xFFF6F6F6),
          primary: accent,
          onPrimary: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
          textPrimary:
              theme?.typography.body?.color ??
              (isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1A1A)),
          textSecondary: isDark
              ? const Color(0xFFC5C5C5)
              : const Color(0xFF606060),
          border: isDark ? const Color(0xFF3D3D3D) : const Color(0xFFE1E1E1),
          divider: isDark ? const Color(0xFF383838) : const Color(0xFFE5E5E5),
          error: isDark ? const Color(0xFFFF99A4) : const Color(0xFFC42B1C),
          success: isDark ? const Color(0xFF6CCB5F) : const Color(0xFF0F7B0F),
          warning: isDark ? const Color(0xFFFCE100) : const Color(0xFF9D5D00),
        );

      case UiStyle.macos:
        final bright =
            cupertino.CupertinoTheme.maybeBrightnessOf(context) ??
            MediaQuery.platformBrightnessOf(context);
        final isDark = bright == Brightness.dark;
        final primary = cupertino.CupertinoTheme.of(context).primaryColor;
        return AdaptivePalette(
          isDark: isDark,
          background: isDark
              ? const Color(0xFF1E1E20)
              : const Color(0xFFF5F5F7),
          surface: isDark ? const Color(0xFF28282C) : const Color(0xFFFFFFFF),
          surfaceVariant: isDark
              ? const Color(0xFF323236)
              : const Color(0xFFEEEEF0),
          primary: primary,
          onPrimary: const Color(0xFFFFFFFF),
          textPrimary: isDark
              ? const Color(0xFFF5F5F7)
              : const Color(0xFF1D1D1F),
          textSecondary: isDark
              ? const Color(0xFFA1A1A6)
              : const Color(0xFF6E6E73),
          border: isDark ? const Color(0xFF3A3A3E) : const Color(0xFFD2D2D7),
          divider: isDark ? const Color(0xFF343438) : const Color(0xFFE5E5EA),
          error: cupertino.CupertinoColors.systemRed.resolveFrom(context),
          success: cupertino.CupertinoColors.systemGreen.resolveFrom(context),
          warning: cupertino.CupertinoColors.systemOrange.resolveFrom(context),
        );

      case UiStyle.linux:
        final theme = material.Theme.of(context);
        final scheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        return AdaptivePalette(
          isDark: isDark,
          background: theme.scaffoldBackgroundColor,
          surface: scheme.surfaceContainerLow,
          surfaceVariant: scheme.surfaceContainerHighest,
          primary: scheme.primary,
          onPrimary: scheme.onPrimary,
          textPrimary: scheme.onSurface,
          textSecondary: scheme.onSurfaceVariant,
          border: scheme.outlineVariant,
          divider: theme.dividerColor,
          error: scheme.error,
          success: isDark ? const Color(0xFF66BB6A) : const Color(0xFF0E8420),
          warning: isDark ? const Color(0xFFFFB74D) : const Color(0xFFE95420),
        );
    }
  }
}
