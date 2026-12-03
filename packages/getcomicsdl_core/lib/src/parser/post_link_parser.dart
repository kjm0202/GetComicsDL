import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../models/download_item.dart';
import '../models/mirror_link.dart';

/// Parsed metadata and downloadable items extracted from a GetComics post body.
class ParsedPostContent {
  const ParsedPostContent({
    required this.items,
    required this.description,
    this.language,
    this.imageFormat,
    this.year,
    this.sizeLabel,
    this.fallbackThumbnailUrl,
  });

  final List<DownloadItem> items;
  final String description;
  final String? language;
  final String? imageFormat;
  final String? year;
  final String? sizeLabel;
  final String? fallbackThumbnailUrl;
}

/// Parses GetComics WordPress post HTML into structured metadata and [DownloadItem]s.
class PostLinkParser {
  static const _noiseSubstrings = [
    'how-to-download',
    'yacreader',
    'comicrack',
    'cdisplayex',
    '7-zip',
    'readcomicsonline',
    'getcomics.org/tag/',
    'getcomics.org/cat/',
    'getcomics.org/category/',
    'getcomics.info/tag/',
    'getcomics.info/cat/',
    'crushon.ai',
    '#comments',
    '#respond',
    'mailto:',
    'javascript:',
  ];

  static final _metaRegex = RegExp(
    r'(Language|Image Format|Year|Size)\s*:\s*([^|\n\r<]+)',
    caseSensitive: false,
  );

  static final _inlineSizeRegex = RegExp(
    r'\((\s*\d+(?:\.\d+)?\s*(?:KB|MB|GB|TB)\s*)\)',
    caseSensitive: false,
  );

  /// Decodes HTML entities and normalizes whitespace.
  static String cleanText(String input) {
    final doc = html_parser.parseFragment(input);
    final raw = doc.text ?? '';
    return raw.replaceAll('\u00A0', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Classifies a mirror anchor based on its label, title attribute, and URL.
  static MirrorLink? classifyMirror({
    required String text,
    required String? titleAttr,
    required String href,
  }) {
    final trimmedHref = href.trim();
    if (trimmedHref.isEmpty) return null;

    final lowerHref = trimmedHref.toLowerCase();
    for (final noise in _noiseSubstrings) {
      if (lowerHref.contains(noise)) return null;
    }

    final rawLabel = cleanText(text.isNotEmpty ? text : (titleAttr ?? ''));
    final upperLabel = '${rawLabel.toUpperCase()} ${(titleAttr ?? '').toUpperCase()}';

    if (upperLabel.contains('READ ONLINE') ||
        upperLabel.contains('HOW TO DOWNLOAD')) {
      return null;
    }

    final uri = Uri.tryParse(trimmedHref);
    if (uri == null || !uri.hasScheme) return null;
    final urlHost = uri.host.toLowerCase();

    MirrorHost host = MirrorHost.unknown;
    MirrorSupport support = MirrorSupport.unsupported;
    int priority = 50;

    if (upperLabel.contains('DOWNLOAD NOW') ||
        upperLabel.contains('MAIN SERVER')) {
      host = MirrorHost.mainServer;
      support = MirrorSupport.supported;
      priority = 0;
    } else if (upperLabel.contains('MIRROR SERVER') ||
        upperLabel == 'MIRROR') {
      host = MirrorHost.mirrorServer;
      support = MirrorSupport.supported;
      priority = 1;
    } else if (upperLabel.contains('PIXELDRAIN') ||
        urlHost.contains('pixeldrain.')) {
      host = MirrorHost.pixeldrain;
      support = MirrorSupport.supported;
      priority = 2;
    } else if (upperLabel.contains('MEDIAFIRE') ||
        urlHost.contains('mediafire.')) {
      host = MirrorHost.mediafire;
      support = MirrorSupport.supported;
      priority = 3;
    } else if (upperLabel.contains('MEGA') ||
        urlHost == 'mega.nz' ||
        urlHost == 'mega.co.nz') {
      host = MirrorHost.mega;
      support = MirrorSupport.supported;
      priority = 4;
    } else if (upperLabel.contains('GOFILE') || urlHost.contains('gofile.')) {
      host = MirrorHost.goFile;
      support = MirrorSupport.supported;
      priority = 5;
    } else if (upperLabel.contains('VIKINGFILE') ||
        urlHost.contains('vikingfile.')) {
      host = MirrorHost.vikingFile;
      support = MirrorSupport.unsupported;
      priority = 6;
    } else if (upperLabel.contains('DATANODES') ||
        urlHost.contains('datanodes.')) {
      host = MirrorHost.dataNodes;
      support = MirrorSupport.unsupported;
      priority = 7;
    } else if (upperLabel.contains('UFILE') || urlHost.contains('ufile.io')) {
      host = MirrorHost.uFile;
      support = MirrorSupport.unsupported;
      priority = 8;
    } else if (upperLabel.contains('WETRANSFER') ||
        urlHost.contains('wetransfer.') ||
        urlHost.contains('we.tl')) {
      host = MirrorHost.weTransfer;
      support = MirrorSupport.unsupported;
      priority = 9;
    } else if (upperLabel.contains('TERABOX') ||
        urlHost.contains('terabox.') ||
        urlHost.contains('1024terabox.') ||
        urlHost.contains('teraboxapp.')) {
      host = MirrorHost.terabox;
      support = MirrorSupport.requiresLogin;
      priority = 90;
    } else if (upperLabel.contains('ZIPPYSHARE') ||
        urlHost.contains('zippyshare.')) {
      host = MirrorHost.zippyshare;
      support = MirrorSupport.deadHost;
      priority = 99;
    } else if (urlHost.contains('getcomics.org') &&
        (uri.path.startsWith('/dls/') || uri.path.startsWith('/dlds/'))) {
      host = MirrorHost.mainServer;
      support = MirrorSupport.supported;
      priority = 0;
    } else {
      return null;
    }

    return MirrorLink(
      label: rawLabel.isEmpty ? host.displayName : rawLabel,
      rawUrl: trimmedHref,
      host: host,
      support: support,
      defaultPriority: priority,
    );
  }

  /// Parses HTML body of a GetComics post.
  static ParsedPostContent parse({
    required int postId,
    required String postTitle,
    required String htmlContent,
  }) {
    final cleanPostTitle = cleanText(postTitle);
    final fragment = html_parser.parseFragment(htmlContent);

    String? language;
    String? imageFormat;
    String? year;
    String? sizeLabel;

    final plainText = _extractPlainText(fragment);
    for (final match in _metaRegex.allMatches(plainText)) {
      final key = match.group(1)?.toLowerCase() ?? '';
      final val = cleanText(match.group(2) ?? '');
      if (val.isEmpty) continue;
      if (key == 'language' && language == null) {
        language = val;
      } else if (key == 'image format' && imageFormat == null) {
        imageFormat = val;
      } else if (key == 'year' && year == null) {
        year = val;
      } else if (key == 'size' && sizeLabel == null) {
        sizeLabel = val;
      }
    }

    String? fallbackThumb;
    for (final img in fragment.querySelectorAll('img')) {
      final src = img.attributes['src'] ?? img.attributes['data-src'];
      if (src != null &&
          src.startsWith('http') &&
          !src.contains('pubadx') &&
          !src.contains('doubleclick')) {
        fallbackThumb = src;
        break;
      }
    }

    final description = _extractDescription(fragment);

    // Pattern A: Multi-file <ul><li> list items containing mirror links
    final items = <DownloadItem>[];
    final consumedAnchors = <Element>{};

    for (final li in fragment.querySelectorAll('li')) {
      final mirrors = _extractMirrorsFromContainer(li, consumedAnchors);
      if (mirrors.isEmpty) continue;

      final labelAndSize = _extractLabelBeforeLinks(li);
      final rawLabel = labelAndSize.$1.isNotEmpty
          ? labelAndSize.$1
          : '$cleanPostTitle #${items.length + 1}';
      final inlineSize = labelAndSize.$2;

      items.add(
        DownloadItem(
          itemKey: _buildItemKey(postId, items.length, rawLabel),
          postId: postId,
          postTitle: cleanPostTitle,
          label: rawLabel,
          sizeLabel: inlineSize,
          mirrors: _dedupeAndSort(mirrors),
        ),
      );
    }

    // Pattern B: Sectioned or single-file .aio-button-center groups
    final aioItems = _extractAioButtonItems(
      fragment: fragment,
      postId: postId,
      cleanPostTitle: cleanPostTitle,
      defaultSize: sizeLabel,
      consumedAnchors: consumedAnchors,
      startIndex: items.length,
    );
    items.addAll(aioItems);

    // Pattern C: Fallback bare download links anywhere else in the post
    if (items.isEmpty) {
      final fallbackMirrors = <MirrorLink>[];
      for (final a in fragment.querySelectorAll('a')) {
        if (consumedAnchors.contains(a)) continue;
        final m = classifyMirror(
          text: a.text,
          titleAttr: a.attributes['title'],
          href: a.attributes['href'] ?? '',
        );
        if (m != null) {
          fallbackMirrors.add(m);
          consumedAnchors.add(a);
        }
      }
      if (fallbackMirrors.isNotEmpty) {
        items.add(
          DownloadItem(
            itemKey: _buildItemKey(postId, 0, cleanPostTitle),
            postId: postId,
            postTitle: cleanPostTitle,
            label: cleanPostTitle,
            sizeLabel: sizeLabel,
            mirrors: _dedupeAndSort(fallbackMirrors),
          ),
        );
      }
    }

    return ParsedPostContent(
      items: items,
      description: description,
      language: language,
      imageFormat: imageFormat,
      year: year,
      sizeLabel: sizeLabel,
      fallbackThumbnailUrl: fallbackThumb,
    );
  }

  static List<DownloadItem> _extractAioButtonItems({
    required DocumentFragment fragment,
    required int postId,
    required String cleanPostTitle,
    required String? defaultSize,
    required Set<Element> consumedAnchors,
    required int startIndex,
  }) {
    final result = <DownloadItem>[];
    String? pendingLabel;
    String? pendingSize = defaultSize;
    var currentMirrors = <MirrorLink>[];
    var currentLabel = cleanPostTitle;
    String? currentSize = defaultSize;

    void flushGroup() {
      if (currentMirrors.isEmpty) return;
      final idx = startIndex + result.length;
      final label = currentLabel.isNotEmpty ? currentLabel : cleanPostTitle;
      result.add(
        DownloadItem(
          itemKey: _buildItemKey(postId, idx, label),
          postId: postId,
          postTitle: cleanPostTitle,
          label: label,
          sizeLabel: currentSize,
          mirrors: _dedupeAndSort(currentMirrors),
        ),
      );
      currentMirrors = <MirrorLink>[];
    }

    void walk(Node node) {
      if (node is! Element) return;
      final tag = node.localName?.toLowerCase();
      final classes = node.classes;

      if (classes.contains('aio-button-center') ||
          classes.contains('aio-pulse')) {
        for (final a in node.querySelectorAll('a')) {
          if (consumedAnchors.contains(a)) continue;
          final m = classifyMirror(
            text: a.text,
            titleAttr: a.attributes['title'],
            href: a.attributes['href'] ?? '',
          );
          if (m != null) {
            if (currentMirrors.isEmpty && pendingLabel != null) {
              currentLabel = pendingLabel!;
              currentSize = pendingSize ?? defaultSize;
            }
            currentMirrors.add(m);
            consumedAnchors.add(a);
          }
        }
        return;
      }

      if (tag == 'h2' || tag == 'h3' || tag == 'h4' || tag == 'p') {
        final hasAioChild = node.querySelector('.aio-button-center') != null;
        if (!hasAioChild) {
          final text = cleanText(node.text);
          final lower = text.toLowerCase();
          final isSectionHeading = text.isNotEmpty &&
              text.length <= 160 &&
              !lower.startsWith('free ') &&
              !lower.contains('how to download') &&
              !lower.contains('the story') &&
              !lower.contains('yac reader');

          if (isSectionHeading) {
            final isMetadataOnly = lower.startsWith('language :') ||
                lower.startsWith('image format :') ||
                lower.startsWith('year :') ||
                lower.startsWith('size :');

            if (isMetadataOnly) {
              final sizeMatch = _metaRegex.allMatches(text).where(
                    (m) => m.group(1)?.toLowerCase() == 'size',
                  );
              if (sizeMatch.isNotEmpty) {
                pendingSize = cleanText(sizeMatch.first.group(2) ?? '');
              }
            } else {
              // Check if paragraph contains a bold title + metadata
              final strong = node.querySelector('strong');
              String candidate = strong != null ? cleanText(strong.text) : text;
              if (candidate.endsWith(':')) {
                candidate = candidate.substring(0, candidate.length - 1).trim();
              }
              final inlineMatch = _inlineSizeRegex.firstMatch(text);
              final inlineSize = inlineMatch != null
                  ? cleanText(inlineMatch.group(1) ?? '')
                  : null;
              final metaSizeMatch = _metaRegex
                  .allMatches(text)
                  .where((m) => m.group(1)?.toLowerCase() == 'size');
              final metaSize = metaSizeMatch.isNotEmpty
                  ? cleanText(metaSizeMatch.first.group(2) ?? '')
                  : null;

              if (candidate.isNotEmpty &&
                  candidate.toLowerCase() != 'language' &&
                  candidate.toLowerCase() != 'download') {
                // If we already collected mirrors for a previous group, flush before starting a new labeled section.
                if (currentMirrors.isNotEmpty) {
                  flushGroup();
                }
                pendingLabel = candidate;
                pendingSize = metaSize ?? inlineSize ?? defaultSize;
              }
            }
          }
        }
      }

      for (final child in node.children) {
        walk(child);
      }
    }

    for (final child in fragment.children) {
      walk(child);
    }
    flushGroup();
    return result;
  }

  static List<MirrorLink> _extractMirrorsFromContainer(
    Element container,
    Set<Element> consumedAnchors,
  ) {
    final mirrors = <MirrorLink>[];
    for (final a in container.querySelectorAll('a')) {
      if (consumedAnchors.contains(a)) continue;
      final m = classifyMirror(
        text: a.text,
        titleAttr: a.attributes['title'],
        href: a.attributes['href'] ?? '',
      );
      if (m != null) {
        mirrors.add(m);
        consumedAnchors.add(a);
      }
    }
    return mirrors;
  }

  static (String, String?) _extractLabelBeforeLinks(Element li) {
    final buffer = StringBuffer();
    for (final node in li.nodes) {
      if (node is Element &&
          (node.localName == 'a' || node.querySelector('a') != null)) {
        // Stop before the first anchor block unless it's a bold wrapper around text only.
        if (node.localName == 'strong' && node.querySelector('a') != null) {
          break;
        }
        if (node.localName == 'a') break;
      }
      buffer.write(node.text ?? '');
      buffer.write(' ');
    }
    var raw = buffer
        .toString()
        .replaceAll('\u00A0', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    raw = raw.replaceFirst(RegExp(r'\s*[:\-–|]+$'), '').trim();

    String? size;
    final match = _inlineSizeRegex.firstMatch(raw);
    if (match != null) {
      size = cleanText(match.group(1) ?? '');
    }
    return (raw, size);
  }

  static List<MirrorLink> _dedupeAndSort(List<MirrorLink> input) {
    final seen = <String>{};
    final out = <MirrorLink>[];
    for (final m in input) {
      if (seen.add(m.rawUrl)) {
        out.add(m);
      }
    }
    out.sort((a, b) => a.defaultPriority.compareTo(b.defaultPriority));
    return out;
  }

  static String _buildItemKey(int postId, int index, String label) {
    final normalized = label
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final shortSlug =
        normalized.length > 48 ? normalized.substring(0, 48) : normalized;
    return '${postId}_${index}_$shortSlug';
  }

  static String _extractPlainText(DocumentFragment fragment) {
    final buffer = StringBuffer();
    for (final p in fragment.querySelectorAll('p, li')) {
      buffer.writeln(p.text.replaceAll('\u00A0', ' '));
    }
    return buffer.toString();
  }

  static String _extractDescription(DocumentFragment fragment) {
    for (final p in fragment.querySelectorAll('p')) {
      final text = cleanText(p.text);
      if (text.length > 40 &&
          !text.toLowerCase().contains('language :') &&
          !text.toLowerCase().contains('download now') &&
          !text.toLowerCase().contains('how-to download')) {
        return text;
      }
    }
    return '';
  }
}
