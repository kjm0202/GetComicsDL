import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../platform_style.dart';

/// Displays a transient banner/toast matching the active desktop UI toolkit.
void showAdaptiveBanner(
  BuildContext context, {
  required String title,
  String? message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final style = UiStyleScope.of(context);
  final fullText = message != null && message.isNotEmpty
      ? '$title — $message'
      : title;

  switch (style) {
    case UiStyle.windows:
      final overlay = Overlay.maybeOf(context);
      final fluentTheme = fluent.FluentTheme.maybeOf(context);
      if (overlay != null && fluentTheme != null) {
        unawaited(
          fluent.displayInfoBar(
            context,
            duration: duration,
            alignment: Alignment.bottomRight,
            builder: (ctx, close) => fluent.InfoBar(
              title: Text(title),
              content: message != null ? Text(message) : null,
              action: actionLabel != null && onAction != null
                  ? fluent.Button(
                      onPressed: () {
                        close();
                        onAction();
                      },
                      child: Text(actionLabel),
                    )
                  : null,
              onClose: close,
            ),
          ),
        );
        return;
      }
      break;

    case UiStyle.linux:
      final messenger = material.ScaffoldMessenger.maybeOf(context);
      if (messenger != null) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          material.SnackBar(
            duration: duration,
            content: Text(fullText),
            action: actionLabel != null && onAction != null
                ? material.SnackBarAction(
                    label: actionLabel,
                    onPressed: onAction,
                  )
                : null,
          ),
        );
        return;
      }
      break;

    case UiStyle.macos:
      final overlay = Overlay.maybeOf(context);
      if (overlay != null) {
        _showMacosOverlayToast(
          context: context,
          overlay: overlay,
          title: title,
          message: message,
          actionLabel: actionLabel,
          onAction: onAction,
          duration: duration,
        );
        return;
      }
      break;
  }
}

void _showMacosOverlayToast({
  required BuildContext context,
  required OverlayState overlay,
  required String title,
  String? message,
  String? actionLabel,
  VoidCallback? onAction,
  required Duration duration,
}) {
  final palette = AdaptivePalette.of(context);
  late OverlayEntry entry;
  var removed = false;

  void dismiss() {
    if (removed) return;
    removed = true;
    if (entry.mounted) {
      entry.remove();
    }
  }

  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: 16,
      right: 16,
      child: cupertino.CupertinoPopupSurface(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                cupertino.CupertinoIcons.bell_fill,
                size: 16,
                color: palette.primary,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    if (message != null && message.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 10),
                cupertino.CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 26),
                  onPressed: () {
                    dismiss();
                    onAction();
                  },
                  child: Text(
                    actionLabel,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              cupertino.CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(24, 24),
                onPressed: dismiss,
                child: Icon(
                  cupertino.CupertinoIcons.xmark,
                  size: 13,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  Timer(duration, dismiss);
}
