import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:yaru/yaru.dart' as yaru;

import '../../l10n/l10n_extensions.dart';
import '../platform_style.dart';

enum AdaptiveButtonVariant { primary, tonal, outlined, text }

/// Global toggle allowing widget tests to disable native AppKit PlatformViews
/// if needed, while keeping native controls active in the real macOS app.
bool adaptiveUseNativePlatformViews = true;

class AdaptiveButton extends StatelessWidget {
  const AdaptiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.sfSymbol,
    this.variant = AdaptiveButtonVariant.outlined,
    this.useNativeControl = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? sfSymbol;
  final AdaptiveButtonVariant variant;

  /// Set `false` inside repeating list items to avoid spawning many AppKit
  /// platform views during scrolling on macOS.
  final bool useNativeControl;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);
    final enabled = onPressed != null;

    switch (style) {
      case UiStyle.windows:
        final content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15),
              const SizedBox(width: 6),
            ],
            Text(label),
          ],
        );
        return switch (variant) {
          AdaptiveButtonVariant.primary || AdaptiveButtonVariant.tonal =>
            fluent.FilledButton(onPressed: onPressed, child: content),
          AdaptiveButtonVariant.outlined =>
            fluent.Button(onPressed: onPressed, child: content),
          AdaptiveButtonVariant.text =>
            fluent.HyperlinkButton(onPressed: onPressed, child: content),
        };

      case UiStyle.macos:
        if (useNativeControl && adaptiveUseNativePlatformViews) {
          final cnStyle = switch (variant) {
            AdaptiveButtonVariant.primary => cn.CNButtonStyle.borderedProminent,
            AdaptiveButtonVariant.tonal => cn.CNButtonStyle.tinted,
            AdaptiveButtonVariant.outlined => cn.CNButtonStyle.bordered,
            AdaptiveButtonVariant.text => cn.CNButtonStyle.plain,
          };
          return cn.CNButton(
            label: label,
            icon: sfSymbol != null ? cn.CNSymbol(sfSymbol!, size: 14) : null,
            customIcon: sfSymbol == null ? icon : null,
            enabled: enabled,
            onPressed: onPressed,
            tint: palette.primary,
            config: cn.CNButtonConfig(
              style: cnStyle,
              shrinkWrap: true,
              minHeight: 30,
              labelFontSize: 13,
              customIconSize: 14,
            ),
          );
        }

        final bg = switch (variant) {
          AdaptiveButtonVariant.primary => palette.primary,
          AdaptiveButtonVariant.tonal => palette.primary.withValues(alpha: 0.14),
          AdaptiveButtonVariant.outlined => palette.surface,
          AdaptiveButtonVariant.text => const Color(0x00000000),
        };
        final fg = switch (variant) {
          AdaptiveButtonVariant.primary => palette.onPrimary,
          AdaptiveButtonVariant.tonal => palette.primary,
          AdaptiveButtonVariant.outlined => palette.textPrimary,
          AdaptiveButtonVariant.text => palette.primary,
        };
        return Opacity(
          opacity: enabled ? 1.0 : 0.45,
          child: cupertino.CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 28),
            onPressed: onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(6),
                border: variant == AdaptiveButtonVariant.outlined
                    ? Border.all(color: palette.border)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 14, color: fg),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

      case UiStyle.linux:
        if (icon != null) {
          return switch (variant) {
            AdaptiveButtonVariant.primary => material.FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 17),
                label: Text(label),
              ),
            AdaptiveButtonVariant.tonal => material.FilledButton.tonalIcon(
                onPressed: onPressed,
                icon: Icon(icon, size: 17),
                label: Text(label),
              ),
            AdaptiveButtonVariant.outlined => material.OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 17),
                label: Text(label),
              ),
            AdaptiveButtonVariant.text => material.TextButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 16),
                label: Text(label),
              ),
          };
        }
        return switch (variant) {
          AdaptiveButtonVariant.primary => material.FilledButton(
              onPressed: onPressed,
              child: Text(label),
            ),
          AdaptiveButtonVariant.tonal => material.FilledButton.tonal(
              onPressed: onPressed,
              child: Text(label),
            ),
          AdaptiveButtonVariant.outlined => material.OutlinedButton(
              onPressed: onPressed,
              child: Text(label),
            ),
          AdaptiveButtonVariant.text => material.TextButton(
              onPressed: onPressed,
              child: Text(label),
            ),
        };
    }
  }
}

class AdaptiveIconButton extends StatelessWidget {
  const AdaptiveIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 18,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    Widget wrapTooltip(Widget child) => tooltip != null
        ? material.Tooltip(message: tooltip!, child: child)
        : child;

    switch (style) {
      case UiStyle.windows:
        final btn = fluent.IconButton(
          icon: Icon(icon, size: size),
          onPressed: onPressed,
        );
        return tooltip != null ? fluent.Tooltip(message: tooltip!, child: btn) : btn;

      case UiStyle.macos:
        return wrapTooltip(
          cupertino.CupertinoButton(
            padding: const EdgeInsets.all(5),
            minimumSize: const Size(28, 28),
            onPressed: onPressed,
            child: Icon(
              icon,
              size: size,
              color: onPressed != null
                  ? palette.textSecondary
                  : palette.textSecondary.withValues(alpha: 0.4),
            ),
          ),
        );

      case UiStyle.linux:
        return material.IconButton(
          tooltip: tooltip,
          icon: Icon(icon, size: size),
          visualDensity: material.VisualDensity.compact,
          onPressed: onPressed,
        );
    }
  }
}

/// Tri-state checkbox (`true`, `false`, `null`) styled per desktop OS.
class AdaptiveCheckbox extends StatelessWidget {
  const AdaptiveCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return fluent.Checkbox(
          checked: value,
          onChanged: onChanged,
        );

      case UiStyle.macos:
        final isChecked = value == true;
        final isIndeterminate = value == null;
        final filled = isChecked || isIndeterminate;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null
              ? null
              : () {
                  if (tristate) {
                    if (value == false) {
                      onChanged!(true);
                    } else {
                      onChanged!(false);
                    }
                  } else {
                    onChanged!(!(value ?? false));
                  }
                },
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: filled ? palette.primary : palette.surface,
                borderRadius: BorderRadius.circular(4.5),
                border: Border.all(
                  color: filled ? palette.primary : palette.border,
                  width: 1.3,
                ),
              ),
              child: filled
                  ? Icon(
                      isIndeterminate
                          ? cupertino.CupertinoIcons.minus
                          : cupertino.CupertinoIcons.checkmark_alt,
                      size: 13,
                      color: palette.onPrimary,
                    )
                  : null,
            ),
          ),
        );

      case UiStyle.linux:
        return yaru.YaruCheckbox(
          value: value,
          tristate: tristate,
          onChanged: onChanged,
        );
    }
  }
}

class AdaptiveSwitch extends StatelessWidget {
  const AdaptiveSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return fluent.ToggleSwitch(
          checked: value,
          onChanged: onChanged,
        );

      case UiStyle.macos:
        if (adaptiveUseNativePlatformViews) {
          return cn.CNSwitch(
            value: value,
            onChanged: onChanged,
            color: palette.primary,
            semanticLabel: semanticLabel,
          );
        }
        return cupertino.CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: palette.primary,
        );

      case UiStyle.linux:
        return yaru.YaruSwitch(
          value: value,
          onChanged: onChanged,
        );
    }
  }
}

class AdaptiveSlider extends StatelessWidget {
  const AdaptiveSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return SizedBox(
          width: double.infinity,
          child: fluent.Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        );

      case UiStyle.macos:
        if (adaptiveUseNativePlatformViews) {
          return cn.CNSlider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            step: divisions != null && divisions! > 0
                ? (max - min) / divisions!
                : null,
            color: palette.primary,
            height: 30,
            onChanged: onChanged,
          );
        }
        return SizedBox(
          width: double.infinity,
          child: cupertino.CupertinoSlider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            activeColor: palette.primary,
            onChanged: onChanged,
          ),
        );

      case UiStyle.linux:
        return material.Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        );
    }
  }
}

class AdaptiveSearchField extends StatelessWidget {
  const AdaptiveSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return fluent.TextBox(
          controller: controller,
          focusNode: focusNode,
          placeholder: placeholder,
          prefix: const Padding(
            padding: EdgeInsets.only(left: 10),
            child: Icon(fluent.FluentIcons.search, size: 14),
          ),
          suffix: controller.text.isNotEmpty
              ? fluent.IconButton(
                  icon: const Icon(fluent.FluentIcons.clear, size: 12),
                  onPressed: () {
                    controller.clear();
                    onClear?.call();
                    onChanged?.call('');
                  },
                )
              : null,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
        );

      case UiStyle.macos:
        return cupertino.CupertinoSearchTextField(
          controller: controller,
          focusNode: focusNode,
          placeholder: placeholder,
          style: TextStyle(fontSize: 13.5, color: palette.textPrimary),
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onSuffixTap: () {
            controller.clear();
            onClear?.call();
            onChanged?.call('');
          },
        );

      case UiStyle.linux:
        return material.TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: material.InputDecoration(
            hintText: placeholder,
            prefixIcon: const Icon(material.Icons.search),
            isDense: true,
            border: const material.OutlineInputBorder(),
            suffixIcon: controller.text.isNotEmpty
                ? material.IconButton(
                    icon: const Icon(material.Icons.clear, size: 18),
                    onPressed: () {
                      controller.clear();
                      onClear?.call();
                      onChanged?.call('');
                    },
                  )
                : null,
          ),
          onChanged: onChanged,
          onSubmitted: onSubmitted,
        );
    }
  }
}

class AdaptiveDropdownOption<T> {
  const AdaptiveDropdownOption({required this.value, required this.label});
  final T value;
  final String label;
}

class AdaptiveDropdown<T> extends StatelessWidget {
  const AdaptiveDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<AdaptiveDropdownOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);
    final selectedLabel = options
            .where((o) => o.value == value)
            .map((o) => o.label)
            .firstOrNull ??
        '';

    switch (style) {
      case UiStyle.windows:
        return fluent.ComboBox<T>(
          value: value,
          items: [
            for (final o in options)
              fluent.ComboBoxItem<T>(value: o.value, child: Text(o.label)),
          ],
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        );

      case UiStyle.macos:
        if (adaptiveUseNativePlatformViews) {
          return cn.CNPopUpButton<T>(
            value: value,
            items: [
              for (final o in options)
                cn.CNPopUpButtonItem<T>(value: o.value, label: o.label),
            ],
            height: 28,
            onChanged: onChanged,
          );
        }
        return cupertino.CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: const Size(0, 28),
          onPressed: () async {
            final chosen = await cupertino.showCupertinoModalPopup<T>(
              context: context,
              builder: (ctx) => cupertino.CupertinoActionSheet(
                actions: [
                  for (final o in options)
                    cupertino.CupertinoActionSheetAction(
                      isDefaultAction: o.value == value,
                      onPressed: () => Navigator.of(ctx).pop(o.value),
                      child: Text(o.label),
                    ),
                ],
                cancelButton: cupertino.CupertinoActionSheetAction(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(context.l10n.cancel),
                ),
              ),
            );
            if (chosen != null) onChanged(chosen);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selectedLabel,
                  style: TextStyle(fontSize: 13, color: palette.textPrimary),
                ),
                const SizedBox(width: 6),
                Icon(
                  cupertino.CupertinoIcons.chevron_up_chevron_down,
                  size: 13,
                  color: palette.textSecondary,
                ),
              ],
            ),
          ),
        );

      case UiStyle.linux:
        return yaru.YaruPopupMenuButton<T>(
          initialValue: value,
          onSelected: onChanged,
          itemBuilder: (ctx) => [
            for (final o in options)
              material.PopupMenuItem<T>(
                value: o.value,
                child: Text(o.label),
              ),
          ],
          child: Text(selectedLabel, style: const TextStyle(fontSize: 13)),
        );
    }
  }
}

class AdaptiveProgressBar extends StatelessWidget {
  const AdaptiveProgressBar({super.key, required this.value});

  /// `0.0..1.0`, or `null` for indeterminate.
  final double? value;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return SizedBox(
          width: double.infinity,
          child: fluent.ProgressBar(
            value: value != null ? (value! * 100.0).clamp(0.0, 100.0) : null,
          ),
        );

      case UiStyle.macos:
        if (value == null) {
          return Row(
            children: [
              const cupertino.CupertinoActivityIndicator(radius: 7),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.surfaceVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Container(
            height: 5,
            width: double.infinity,
            color: palette.surfaceVariant,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value!.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        );

      case UiStyle.linux:
        return yaru.YaruLinearProgressIndicator(value: value);
    }
  }
}

class AdaptiveFilterChip extends StatelessWidget {
  const AdaptiveFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return fluent.ToggleButton(
          checked: selected,
          onChanged: (_) => onTap(),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        );

      case UiStyle.macos:
        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? palette.primary : palette.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? palette.onPrimary : palette.textPrimary,
              ),
            ),
          ),
        );

      case UiStyle.linux:
        return material.ChoiceChip(
          label: Text(label, style: const TextStyle(fontSize: 12)),
          selected: selected,
          visualDensity: material.VisualDensity.compact,
          onSelected: (_) => onTap(),
        );
    }
  }
}

class AdaptiveCard extends StatelessWidget {
  const AdaptiveCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final style = UiStyleScope.of(context);
    final palette = AdaptivePalette.of(context);

    switch (style) {
      case UiStyle.windows:
        return Padding(
          padding: margin,
          child: fluent.Card(
            padding: padding,
            child: child,
          ),
        );

      case UiStyle.macos:
        return Container(
          margin: margin,
          padding: padding,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        );

      case UiStyle.linux:
        return material.Card(
          margin: margin,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: padding,
            child: child,
          ),
        );
    }
  }
}

/// Platform-safe horizontal divider that does not require a Material Theme ancestor.
class AdaptiveDivider extends StatelessWidget {
  const AdaptiveDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Container(height: 1, color: palette.divider);
  }
}

/// Platform-safe vertical divider that does not require a Material Theme ancestor.
class AdaptiveVerticalDivider extends StatelessWidget {
  const AdaptiveVerticalDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Container(width: 1, color: palette.divider);
  }
}
