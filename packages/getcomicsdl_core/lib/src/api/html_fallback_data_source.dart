import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import '../models/comic_post.dart';
import '../parser/post_link_parser.dart';
import 'getcomics_data_source.dart';
import 'wp_rest_data_source.dart';

/// HTML scraping fallback when WordPress REST API is unavailable or restricted.
class HtmlFallbackDataSource implements GetComicsDataSource {
  HtmlFallbackDataSource({
    http.Client? client,
    this.baseUrl = 'https://getcomics.org',
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;
  final String baseUrl;

  Map<String, String> get _headers => const {
        'User-Agent': WpRestDataSource.defaultUserAgent,
        'Accept': 'text/html,application/xhtml+xml',
      };

  @override
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return SearchResultPage(
        query: query,
        page: page,
        perPage: perPage,
        totalItems: 0,
        totalPages: 0,
        posts: const [],
      );
    }

    final uri = page <= 1
        ? Uri.parse(baseUrl).replace(queryParameters: {'s': trimmed})
        : Uri.parse('$baseUrl/page/$page/')
            .replace(queryParameters: {'s': trimmed});

    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) {
      return SearchResultPage(
        query: query,
        page: page,
        perPage: perPage,
        totalItems: 0,
        totalPages: 0,
        posts: const [],
      );
    }
    if (response.statusCode != 200) {
      throw GetComicsApiException(
        'HTML search returned HTTP ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    final doc = html_parser.parse(response.body);
    final articles = doc.querySelectorAll('article.post');

    final postUrls = <String>[];
    for (final article in articles) {
      final anchor =
          article.querySelector('h1.post-title a, h2.post-title a, a.post-title');
      final href = anchor?.attributes['href'];
      if (href != null && href.isNotEmpty) {
        postUrls.add(href);
      }
    }

    final posts = <ComicPost>[];
    for (final url in postUrls.take(perPage)) {
      final post = await getPostByUrl(url);
      if (post != null) posts.add(post);
    }

    var totalPages = page;
    final pageLinks = doc.querySelectorAll('.pagination a, .nav-links a');
    for (final link in pageLinks) {
      final num = int.tryParse(link.text.trim());
      if (num != null && num > totalPages) totalPages = num;
    }

    return SearchResultPage(
      query: query,
      page: page,
      perPage: perPage,
      totalItems: posts.length,
      totalPages: totalPages,
      posts: posts,
    );
  }

  @override
  Future<ComicPost?> getPostById(int id) => getPostByUrl('$baseUrl/?p=$id');

  @override
  Future<ComicPost?> getPostByUrl(String url) async {
    final normalizedUrl = url.replaceFirst('getcomics.info', 'getcomics.org');
    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null) return null;

    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;

    final doc = html_parser.parse(response.body);
    final titleEl = doc.querySelector('h1.post-title, h1.entry-title');
    final title = PostLinkParser.cleanText(titleEl?.text ?? 'Untitled');
    final contentEl = doc.querySelector('.post-content, .entry-content');
    final contentHtml = contentEl?.innerHtml ?? '';

    final idMatch = RegExp(r'post-(\d+)').firstMatch(
      doc.querySelector('article')?.attributes['id'] ?? '',
    );
    final postId = int.tryParse(idMatch?.group(1) ?? '') ??
        normalizedUrl.hashCode.abs();

    final parsed = PostLinkParser.parse(
      postId: postId,
      postTitle: title,
      htmlContent: contentHtml,
    );

    final ogImage = doc
        .querySelector('meta[property="og:image"]')
        ?.attributes['content'];

    return ComicPost(
      id: postId,
      title: title,
      slug: uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull ?? '',
      url: normalizedUrl,
      publishedAt: DateTime.now(),
      thumbnailUrl: ogImage ?? parsed.fallbackThumbnailUrl,
      language: parsed.language,
      imageFormat: parsed.imageFormat,
      year: parsed.year,
      sizeLabel: parsed.sizeLabel,
      description: parsed.description,
      items: parsed.items,
      categories: const [],
    );
  }

  @override
  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

/// Primary WP REST API data source with automatic HTML scraping fallback.
class FallbackGetComicsDataSource implements GetComicsDataSource {
  FallbackGetComicsDataSource({
    GetComicsDataSource? primary,
    GetComicsDataSource? fallback,
  })  : _primary = primary ?? WpRestDataSource(),
        _fallback = fallback ?? HtmlFallbackDataSource();

  final GetComicsDataSource _primary;
  final GetComicsDataSource _fallback;

  @override
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      return await _primary.search(query, page: page, perPage: perPage);
    } on GetComicsApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || (e.statusCode ?? 0) >= 500) {
        return _fallback.search(query, page: page, perPage: perPage);
      }
      rethrow;
    }
  }

  @override
  Future<ComicPost?> getPostById(int id) async {
    try {
      return await _primary.getPostById(id);
    } on GetComicsApiException {
      return _fallback.getPostById(id);
    }
  }

  @override
  Future<ComicPost?> getPostByUrl(String url) async {
    try {
      final post = await _primary.getPostByUrl(url);
      if (post != null) return post;
    } on GetComicsApiException {
      // Fall through to HTML fallback.
    }
    return _fallback.getPostByUrl(url);
  }

  @override
  void close() {
    _primary.close();
    _fallback.close();
  }
}
