import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../l10n/l10n_extensions.dart';
import '../../platform/desktop_platform.dart';
import '../adaptive/adaptive.dart';
import '../platform_style.dart';

/// Displays a [ComicPost] with tri-state checkbox selection, mirror availability
/// badges, completion status badge, and expandable accordion for sub-files.
class ComicPostCard extends StatefulWidget {
  const ComicPostCard({
    super.key,
    required this.post,
    required this.selectionState,
    required this.selectedItemKeys,
    required this.completedItemKeys,
    required this.onTogglePost,
    required this.onToggleItem,
  });

  final ComicPost post;
  final bool? selectionState;
  final Set<String> selectedItemKeys;
  final Set<String> completedItemKeys;
  final VoidCallback onTogglePost;
  final void Function(DownloadItem item) onToggleItem;

  @override
  State<ComicPostCard> createState() => _ComicPostCardState();
}

class _ComicPostCardState extends State<ComicPostCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    final l10n = context.l10n;
    final post = widget.post;

    final completedCount = post.items
        .where((i) => widget.completedItemKeys.contains(i.itemKey))
        .length;
    final allCompleted =
        post.items.isNotEmpty && completedCount == post.items.length;
    final partialCompleted = completedCount > 0 && !allCompleted;

    return AdaptiveCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTogglePost,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AdaptiveCheckbox(
                    tristate: true,
                    value: widget.selectionState,
                    onChanged: (_) => widget.onTogglePost(),
                  ),
                  const SizedBox(width: 6),
                  _Thumbnail(url: post.thumbnailUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                post.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            AdaptiveIconButton(
                              tooltip: l10n.openPostInBrowserTooltip,
                              icon: cupertino.CupertinoIcons.arrow_up_right_square,
                              onPressed: () =>
                                  DesktopPlatform.openExternalUrl(post.url),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (post.year != null)
                              _MetaChip(
                                label: post.year!,
                                icon: cupertino.CupertinoIcons.calendar,
                              ),
                            if (post.sizeLabel != null)
                              _MetaChip(
                                label: post.sizeLabel!,
                                icon: cupertino.CupertinoIcons.tray_full,
                              ),
                            _MetaChip(
                              label: l10n.fileCountChip(post.items.length),
                              icon: cupertino.CupertinoIcons.doc_on_doc,
                            ),
                            if (allCompleted)
                              _StatusBadge(
                                label: l10n.downloadCompletedBadge,
                                color: palette.success,
                              )
                            else if (partialCompleted)
                              _StatusBadge(
                                label: l10n.partialCompletedBadge(
                                  completedCount,
                                  post.items.length,
                                ),
                                color: const Color(0xFF00897B),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (!post.hasAnySupportedMirror)
                              _StatusBadge(
                                label: l10n.noSupportedMirrorsBadge,
                                color: palette.error,
                              )
                            else
                              for (final host in post.availableHosts)
                                _MirrorChip(host: host),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (post.items.isNotEmpty)
                    AdaptiveIconButton(
                      key: ValueKey('expand_post_${post.id}'),
                      tooltip: _expanded
                          ? l10n.collapseFilesTooltip
                          : l10n.expandFilesTooltip,
                      icon: _expanded
                          ? cupertino.CupertinoIcons.chevron_up
                          : cupertino.CupertinoIcons.chevron_down,
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                ],
              ),
            ),
          ),
          if (_expanded && post.items.isNotEmpty) ...[
            const AdaptiveDivider(),
            Container(
              color: palette.surfaceVariant.withValues(alpha: 0.45),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  for (final item in post.items)
                    _SubItemRow(
                      item: item,
                      selected: widget.selectedItemKeys.contains(item.itemKey),
                      completed:
                          widget.completedItemKeys.contains(item.itemKey),
                      onToggle: () => widget.onToggleItem(item),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubItemRow extends StatelessWidget {
  const _SubItemRow({
    required this.item,
    required this.selected,
    required this.completed,
    required this.onToggle,
  });

  final DownloadItem item;
  final bool selected;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const SizedBox(width: 24),
            AdaptiveCheckbox(
              key: ValueKey('item_checkbox_${item.itemKey}'),
              value: selected,
              onChanged: (_) => onToggle(),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 13.5,
                  color: palette.textPrimary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            if (item.sizeLabel != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  item.sizeLabel!,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            if (completed)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _StatusBadge(
                  label: context.l10n.itemCompletedBadge,
                  color: palette.success,
                ),
              ),
            Wrap(
              spacing: 4,
              children: [
                for (final m in item.mirrors.take(4))
                  _MirrorChip(host: m.host, compact: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 58,
        height: 84,
        color: palette.surfaceVariant,
        child: url == null || url!.isEmpty
            ? Icon(
                cupertino.CupertinoIcons.book,
                color: palette.textSecondary,
              )
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  cupertino.CupertinoIcons.photo,
                  color: palette.textSecondary,
                ),
              ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: palette.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: palette.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: palette.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class _MirrorChip extends StatelessWidget {
  const _MirrorChip({required this.host, this.compact = false});

  final MirrorHost host;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AdaptivePalette.of(context);
    final isSupported = host == MirrorHost.mainServer ||
        host == MirrorHost.mirrorServer ||
        host == MirrorHost.pixeldrain ||
        host == MirrorHost.mediafire ||
        host == MirrorHost.mega ||
        host == MirrorHost.goFile;
    final isDead = host == MirrorHost.zippyshare;

    final color = isDead
        ? palette.textSecondary
        : (isSupported ? palette.primary : palette.warning);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        host.displayName,
        style: TextStyle(
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w500,
          color: color,
          decoration: isDead ? TextDecoration.lineThrough : TextDecoration.none,
        ),
      ),
    );
  }
}
