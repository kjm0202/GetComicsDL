import 'download_item.dart';
import 'mirror_link.dart';

/// Represents a GetComics WordPress post and its parsed downloadable items.
class ComicPost {
  const ComicPost({
    required this.id,
    required this.title,
    required this.slug,
    required this.url,
    required this.publishedAt,
    required this.description,
    required this.items,
    required this.categories,
    this.thumbnailUrl,
    this.language,
    this.imageFormat,
    this.year,
    this.sizeLabel,
  });

  final int id;
  final String title;
  final String slug;
  final String url;
  final DateTime publishedAt;
  final String? thumbnailUrl;
  final String? language;
  final String? imageFormat;
  final String? year;
  final String? sizeLabel;
  final String description;
  final List<DownloadItem> items;
  final List<int> categories;

  bool get hasAnySupportedMirror =>
      items.any((item) => item.hasSupportedMirror);

  Set<MirrorHost> get availableHosts => {
        for (final item in items)
          for (final m in item.mirrors) m.host,
      };
}

/// Paginated search response from GetComics.
class SearchResultPage {
  const SearchResultPage({
    required this.query,
    required this.page,
    required this.perPage,
    required this.totalItems,
    required this.totalPages,
    required this.posts,
  });

  final String query;
  final int page;
  final int perPage;
  final int totalItems;
  final int totalPages;
  final List<ComicPost> posts;

  bool get hasNextPage => page < totalPages;
}
