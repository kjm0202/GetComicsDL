import 'package:flutter/material.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../../platform/desktop_platform.dart';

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final post = widget.post;

    final completedCount = post.items
        .where((i) => widget.completedItemKeys.contains(i.itemKey))
        .length;
    final allCompleted =
        post.items.isNotEmpty && completedCount == post.items.length;
    final partialCompleted = completedCount > 0 && !allCompleted;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onTogglePost,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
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
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: '브라우저에서 게시물 열기',
                              icon: const Icon(Icons.open_in_new, size: 18),
                              visualDensity: VisualDensity.compact,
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
                              _MetaChip(label: post.year!, icon: Icons.calendar_today),
                            if (post.sizeLabel != null)
                              _MetaChip(label: post.sizeLabel!, icon: Icons.sd_storage),
                            _MetaChip(
                              label: '파일 ${post.items.length}개',
                              icon: Icons.folder_zip,
                            ),
                            if (allCompleted)
                              _StatusBadge(
                                label: '다운로드 완료',
                                color: Colors.green.shade700,
                              )
                            else if (partialCompleted)
                              _StatusBadge(
                                label: '일부 완료 ($completedCount/${post.items.length})',
                                color: Colors.teal.shade700,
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
                                label: '자동 미러 없음 (브라우저/로그인 필요)',
                                color: scheme.error,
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
                    IconButton(
                      key: ValueKey('expand_post_${post.id}'),
                      tooltip: _expanded ? '파일 목록 접기' : '개별 파일 선택 펼치기',
                      icon: Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                ],
              ),
            ),
          ),
          if (_expanded && post.items.isNotEmpty) ...[
            const Divider(height: 1),
            Container(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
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
    final theme = Theme.of(context);
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const SizedBox(width: 28),
            Checkbox(
              key: ValueKey('item_checkbox_${item.itemKey}'),
              value: selected,
              onChanged: (_) => onToggle(),
            ),
            Expanded(
              child: Text(
                item.label,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            if (item.sizeLabel != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  item.sizeLabel!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (completed)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _StatusBadge(
                  label: '완료됨',
                  color: Colors.green.shade700,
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
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 58,
        height: 84,
        color: scheme.surfaceContainerHighest,
        child: url == null || url!.isEmpty
            ? Icon(Icons.menu_book, color: scheme.onSurfaceVariant)
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.broken_image_outlined,
                  color: scheme.onSurfaceVariant,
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
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: scheme.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: scheme.onSecondaryContainer,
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
    final scheme = Theme.of(context).colorScheme;
    final isSupported = host == MirrorHost.mainServer ||
        host == MirrorHost.mirrorServer ||
        host == MirrorHost.pixeldrain ||
        host == MirrorHost.mediafire ||
        host == MirrorHost.mega ||
        host == MirrorHost.goFile;
    final isDead = host == MirrorHost.zippyshare;

    final color = isDead
        ? scheme.outline
        : (isSupported ? scheme.primary : Colors.orange.shade800);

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
          decoration: isDead ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
