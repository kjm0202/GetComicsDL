import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'adaptive_controls.dart';
import '../platform_style.dart';

/// Shows a platform-native confirmation dialog.
Future<bool> showAdaptiveConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '확인',
  String cancelLabel = '취소',
  bool destructive = false,
}) async {
  final style = UiStyleScope.of(context);
  switch (style) {
    case UiStyle.windows:
      final result = await fluent.showDialog<bool>(
        context: context,
        builder: (ctx) => fluent.ContentDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            fluent.Button(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(cancelLabel),
            ),
            fluent.FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
      return result == true;

    case UiStyle.macos:
      final result = await cupertino.showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => cupertino.CupertinoAlertDialog(
          title: Text(title),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(message),
          ),
          actions: [
            cupertino.CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(cancelLabel),
            ),
            cupertino.CupertinoDialogAction(
              isDestructiveAction: destructive,
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
      return result == true;

    case UiStyle.linux:
      final result = await material.showDialog<bool>(
        context: context,
        builder: (ctx) => material.AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            material.TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(cancelLabel),
            ),
            material.FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
      return result == true;
  }
}

/// Shows a platform-styled modal dialog with rich body content and action buttons.
Future<void> showAdaptiveDetailDialog(
  BuildContext context, {
  required String title,
  required Widget body,
  String? secondaryActionLabel,
  VoidCallback? onSecondaryAction,
  String closeLabel = '닫기',
}) async {
  final style = UiStyleScope.of(context);
  final palette = AdaptivePalette.of(context);

  switch (style) {
    case UiStyle.windows:
      await fluent.showDialog<void>(
        context: context,
        builder: (ctx) => UiStyleScope(
          style: style,
          child: fluent.ContentDialog(
            constraints: const BoxConstraints(maxWidth: 540, maxHeight: 520),
            title: Text(title),
            content: body,
            actions: [
              if (secondaryActionLabel != null && onSecondaryAction != null)
                fluent.Button(
                  onPressed: onSecondaryAction,
                  child: Text(secondaryActionLabel),
                ),
              fluent.FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(closeLabel),
              ),
            ],
          ),
        ),
      );

    case UiStyle.macos:
      await cupertino.showCupertinoDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => UiStyleScope(
          style: style,
          child: Center(
            child: cupertino.CupertinoPopupSurface(
              child: Container(
                width: 540,
                constraints: const BoxConstraints(maxHeight: 520),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Flexible(child: body),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (secondaryActionLabel != null &&
                            onSecondaryAction != null) ...[
                          AdaptiveButton(
                            label: secondaryActionLabel,
                            variant: AdaptiveButtonVariant.outlined,
                            useNativeControl: false,
                            onPressed: onSecondaryAction,
                          ),
                          const SizedBox(width: 8),
                        ],
                        AdaptiveButton(
                          label: closeLabel,
                          variant: AdaptiveButtonVariant.primary,
                          useNativeControl: false,
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

    case UiStyle.linux:
      await material.showDialog<void>(
        context: context,
        builder: (ctx) => UiStyleScope(
          style: style,
          child: material.AlertDialog(
            title: Text(title),
            content: SizedBox(width: 520, child: body),
            actions: [
              if (secondaryActionLabel != null && onSecondaryAction != null)
                material.TextButton(
                  onPressed: onSecondaryAction,
                  child: Text(secondaryActionLabel),
                ),
              material.FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(closeLabel),
              ),
            ],
          ),
        ),
      );
  }
}
