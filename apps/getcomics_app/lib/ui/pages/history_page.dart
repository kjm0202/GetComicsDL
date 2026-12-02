import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../platform/desktop_platform.dart';
import '../../state/core_providers.dart';
import '../formatters.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(historyProvider);
    final q = _filter.trim().toLowerCase();
    final filtered = q.isEmpty
        ? entries
        : entries
            .where(
              (e) =>
                  e.fileName.toLowerCase().contains(q) ||
                  e.postTitle.toLowerCase().contains(q) ||
                  (e.searchQuery?.toLowerCase().contains(q) ?? false),
            )
            .toList();

    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: '다운로드 이력 검색...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) => setState(() => _filter = val),
                ),
              ),
              const SizedBox(width: 12),
              Text('총 ${filtered.length}건', style: theme.textTheme.bodyMedium),
              const Spacer(),
              IconButton(
                tooltip: '새로고침',
                onPressed: () => ref.read(historyProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
              ),
              if (entries.isNotEmpty)
                TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('이력 전체 삭제'),
                        content: const Text(
                          '다운로드 완료 이력을 모두 삭제할까요? (실제 저장된 파일은 삭제되지 않습니다)',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('취소'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('삭제'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(historyProvider.notifier).clearAll();
                    }
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('이력 비우기'),
                ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    '다운로드 완료 이력이 없습니다.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, idx) {
                    final e = filtered[idx];
                    final exists = File(e.savedPath).existsSync();
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: Icon(
                          exists ? Icons.check_circle : Icons.file_present,
                          color: exists
                              ? Colors.green.shade700
                              : theme.colorScheme.outline,
                        ),
                        title: Text(
                          e.fileName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${e.postTitle} · ${UiFormatters.formatBytes(e.fileSizeBytes)} · '
                          '${e.mirrorHost.displayName} · ${UiFormatters.formatDate(e.completedAt)}\n'
                          '${e.savedPath}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(
                                exists ? '파일 있음' : '이동/삭제됨',
                                style: const TextStyle(fontSize: 11),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: '폴더 열기',
                              icon: const Icon(Icons.folder_open),
                              onPressed: () =>
                                  DesktopPlatform.openFolderInFileManager(
                                e.savedPath,
                              ),
                            ),
                            IconButton(
                              tooltip: '이력 삭제',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref
                                  .read(historyProvider.notifier)
                                  .deleteEntry(e.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
