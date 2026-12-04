import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../adaptive/adaptive.dart';
import '../platform_style.dart';

/// Opens a platform-adaptive dialog allowing the user to configure and start a
/// multi-page batch download for [query].
Future<BatchDownloadConfig?> showBatchDownloadDialog(
  BuildContext context, {
  required String query,
  required int estimatedTotalItems,
  required int estimatedTotalPages,
  required AppSettings currentSettings,
}) {
  final style = UiStyleScope.of(context);

  Widget builder(BuildContext ctx) => UiStyleScope(
        style: style,
        child: _BatchDownloadDialog(
          query: query,
          estimatedItems: estimatedTotalItems,
          estimatedPages: estimatedTotalPages,
          currentSettings: currentSettings,
          style: style,
        ),
      );

  return switch (style) {
    UiStyle.macos => cupertino.showCupertinoDialog<BatchDownloadConfig>(
        context: context,
        barrierDismissible: true,
        builder: builder,
      ),
    UiStyle.windows => fluent.showDialog<BatchDownloadConfig>(
        context: context,
        builder: builder,
      ),
    UiStyle.linux => material.showDialog<BatchDownloadConfig>(
        context: context,
        builder: builder,
      ),
  };
}

class _BatchDownloadDialog extends StatefulWidget {
  const _BatchDownloadDialog({
    required this.query,
    required this.estimatedItems,
    required this.estimatedPages,
    required this.currentSettings,
    required this.style,
  });

  final String query;
  final int estimatedItems;
  final int estimatedPages;
  final AppSettings currentSettings;
  final UiStyle style;

  @override
  State<_BatchDownloadDialog> createState() => _BatchDownloadDialogState();
}

class _BatchDownloadDialogState extends State<_BatchDownloadDialog> {
  final _startController = TextEditingController(text: '1');
  final _maxPagesController = TextEditingController();
  final _maxPostsController = TextEditingController();
  final _perPageController = TextEditingController(text: '20');
  final _delayController = TextEditingController(text: '500');

  FolderOrganizeMode _organizeMode = FolderOrganizeMode.byQueryAndPost;
  bool _skipCompleted = true;
  bool _skipUnsupportedOnly = false;
  String? _error;

  @override
  void dispose() {
    _startController.dispose();
    _maxPagesController.dispose();
    _maxPostsController.dispose();
    _perPageController.dispose();
    _delayController.dispose();
    super.dispose();
  }

  int? _readInt(
    AppLocalizations l10n,
    TextEditingController controller,
    String label, {
    bool optional = false,
    int min = 1,
    int? max,
  }) {
    final raw = controller.text.trim();
    if (raw.isEmpty && optional) return null;
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < min || (max != null && parsed > max)) {
      throw FormatException(
        max == null
            ? l10n.batchRangeMinError(label, min)
            : l10n.batchRangeMinMaxError(label, min, max),
      );
    }
    return parsed;
  }

  void _submit() {
    final l10n = context.l10n;
    try {
      final trimmedQuery = widget.query.trim();
      if (trimmedQuery.isEmpty) {
        throw FormatException(l10n.batchEmptyQueryError);
      }
      final config = BatchDownloadConfig(
        query: trimmedQuery,
        startPage: _readInt(l10n, _startController, l10n.batchStartPage)!,
        maxPages: _readInt(
          l10n,
          _maxPagesController,
          l10n.batchMaxPages,
          optional: true,
        ),
        maxPosts: _readInt(
          l10n,
          _maxPostsController,
          l10n.batchMaxPosts,
          optional: true,
        ),
        perPage: _readInt(
          l10n,
          _perPageController,
          l10n.batchPerPage,
          max: 100,
        )!,
        pageDelay: Duration(
          milliseconds: _readInt(
            l10n,
            _delayController,
            l10n.batchPageDelayMs,
            min: 0,
          )!,
        ),
        skipCompleted: _skipCompleted,
        skipUnsupportedOnly: _skipUnsupportedOnly,
        organizeModeOverride: _organizeMode,
      );
      Navigator.of(context).pop(config);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  Widget _buildNumberField(
    String label,
    TextEditingController controller, {
    required AdaptivePalette palette,
    String? hint,
    Key? fieldKey,
  }) {
    final formatters = [FilteringTextInputFormatter.digitsOnly];
    final Widget field = switch (widget.style) {
      UiStyle.macos => cupertino.CupertinoTextField(
          key: fieldKey,
          controller: controller,
          placeholder: hint,
          keyboardType: TextInputType.number,
          inputFormatters: formatters,
          style: TextStyle(fontSize: 13.5, color: palette.textPrimary),
        ),
      UiStyle.windows => fluent.TextBox(
          key: fieldKey,
          controller: controller,
          placeholder: hint,
          keyboardType: TextInputType.number,
          inputFormatters: formatters,
        ),
      UiStyle.linux => material.TextField(
          key: fieldKey,
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: formatters,
          decoration: material.InputDecoration(
            hintText: hint,
            isDense: true,
            border: const material.OutlineInputBorder(),
          ),
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: palette.textPrimary,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 4),
        field,
      ],
    );
  }

  Widget _buildToggle(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
    AdaptivePalette palette,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: palette.textPrimary,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AdaptiveSwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: label,
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, AdaptivePalette palette) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.batchDialogQuery(widget.query),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.batchDialogEstimate(
              widget.estimatedItems,
              widget.estimatedPages,
            ),
            style: TextStyle(
              fontSize: 12,
              color: palette.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildNumberField(
                  l10n.batchStartPage,
                  _startController,
                  palette: palette,
                  fieldKey: const ValueKey('batch_start_page_field'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildNumberField(
                  l10n.batchMaxPages,
                  _maxPagesController,
                  palette: palette,
                  hint: l10n.batchMaxPagesHint,
                  fieldKey: const ValueKey('batch_max_pages_field'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildNumberField(
                  l10n.batchMaxPosts,
                  _maxPostsController,
                  palette: palette,
                  hint: l10n.batchMaxPostsHint,
                  fieldKey: const ValueKey('batch_max_posts_field'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildNumberField(
                  l10n.batchPerPage,
                  _perPageController,
                  palette: palette,
                  fieldKey: const ValueKey('batch_per_page_field'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildNumberField(
            l10n.batchPageDelayMs,
            _delayController,
            palette: palette,
            fieldKey: const ValueKey('batch_delay_ms_field'),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.batchOrganizeMode,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: palette.textPrimary,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 4),
          AdaptiveDropdown<FolderOrganizeMode>(
            value: _organizeMode,
            options: [
              for (final mode in FolderOrganizeMode.values)
                AdaptiveDropdownOption(
                  value: mode,
                  label: mode.localizedName(l10n),
                ),
            ],
            onChanged: (value) => setState(() => _organizeMode = value),
          ),
          const SizedBox(height: 10),
          _buildToggle(
            l10n.batchSkipCompleted,
            _skipCompleted,
            (v) => setState(() => _skipCompleted = v),
            palette,
          ),
          _buildToggle(
            l10n.batchSkipUnsupported,
            _skipUnsupportedOnly,
            (v) => setState(() => _skipUnsupportedOnly = v),
            palette,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(
                fontSize: 12.5,
                color: palette.error,
                decoration: TextDecoration.none,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.batchSaveLocationSummary(
              widget.currentSettings.downloadDirectory,
              widget.currentSettings.duplicatePolicy.localizedName(l10n),
            ),
            style: TextStyle(
              fontSize: 11.5,
              color: palette.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.65;
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SizedBox(
        width: 440,
        child: _buildFormContent(context, palette),
      ),
    );

    switch (widget.style) {
      case UiStyle.macos:
        return Center(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: cupertino.CupertinoPopupSurface(
                child: Container(
                  width: 480,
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
                        l10n.batchDialogTitle,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Flexible(child: content),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AdaptiveButton(
                            label: l10n.cancel,
                            variant: AdaptiveButtonVariant.outlined,
                            useNativeControl: false,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                          AdaptiveButton(
                            label: l10n.batchStartButton,
                            variant: AdaptiveButtonVariant.primary,
                            useNativeControl: false,
                            onPressed: _submit,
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

      case UiStyle.windows:
        return fluent.ContentDialog(
          constraints: const BoxConstraints(maxWidth: 500),
          title: Text(l10n.batchDialogTitle),
          content: content,
          actions: [
            fluent.Button(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            fluent.FilledButton(
              onPressed: _submit,
              child: Text(l10n.batchStartButton),
            ),
          ],
        );

      case UiStyle.linux:
        return material.AlertDialog(
          title: Text(l10n.batchDialogTitle),
          content: content,
          actions: [
            material.TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            material.FilledButton(
              onPressed: _submit,
              child: Text(l10n.batchStartButton),
            ),
          ],
        );
    }
  }
}
