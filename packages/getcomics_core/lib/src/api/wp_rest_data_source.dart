import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/comic_post.dart';
import '../parser/post_link_parser.dart';
import 'getcomics_data_source.dart';

/// WordPress REST API client for https://getcomics.org.
class WpRestDataSource implements GetComicsDataSource {
  WpRestDataSource({
    http.Client? client,
    this.baseUrl = 'https://getcomics.org',
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const String defaultUserAgent =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
      'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  final http.Client _client;
  final bool _ownsClient;
  final String baseUrl;

  Map<String, String> get _headers => const {
        'User-Agent': defaultUserAgent,
        'Accept': 'application/json',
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

    final safePerPage = perPage.clamp(1, 100);
    final uri = Uri.parse('$baseUrl/wp-json/wp/v2/posts').replace(
      queryParameters: {
        'search': trimmed,
        'page': '$page',
        'per_page': '$safePerPage',
        '_embed': 'wp:featuredmedia',
      },
    );

    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 400 &&
        response.body.contains('rest_post_invalid_page_number')) {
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
        'WP REST API returned HTTP ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw GetComicsApiException('Unexpected WP REST API JSON shape');
    }

    final totalItems =
        int.tryParse(response.headers['x-wp-total'] ?? '') ?? decoded.length;
    final totalPages =
        int.tryParse(response.headers['x-wp-totalpages'] ?? '') ?? 1;

    final posts = decoded
        .whereType<Map<String, dynamic>>()
        .map(_parsePostJson)
        .toList();

    return SearchResultPage(
      query: query,
      page: page,
      perPage: perPage,
      totalItems: totalItems,
      totalPages: totalPages,
      posts: posts,
    );
  }

  @override
  Future<ComicPost?> getPostById(int id) async {
    final uri = Uri.parse('$baseUrl/wp-json/wp/v2/posts/$id')
        .replace(queryParameters: {'_embed': 'wp:featuredmedia'});
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw GetComicsApiException(
        'WP REST API post $id returned HTTP ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    return _parsePostJson(decoded);
  }

  @override
  Future<ComicPost?> getPostByUrl(String url) async {
    final slug = _extractSlug(url);
    if (slug == null) return null;

    final uri = Uri.parse('$baseUrl/wp-json/wp/v2/posts').replace(
      queryParameters: {
        'slug': slug,
        '_embed': 'wp:featuredmedia',
      },
    );
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw GetComicsApiException(
        'WP REST API slug "$slug" returned HTTP ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List || decoded.isEmpty) return null;
    final first = decoded.first;
    if (first is! Map<String, dynamic>) return null;
    return _parsePostJson(first);
  }

  ComicPost _parsePostJson(Map<String, dynamic> json) {
    final id = json['id'] as int? ?? 0;
    final titleObj = json['title'] as Map<String, dynamic>?;
    final rawTitle = titleObj?['rendered'] as String? ?? 'Untitled';
    final title = PostLinkParser.cleanText(rawTitle);

    final contentObj = json['content'] as Map<String, dynamic>?;
    final htmlContent = contentObj?['rendered'] as String? ?? '';

    final parsed = PostLinkParser.parse(
      postId: id,
      postTitle: title,
      htmlContent: htmlContent,
    );

    final embedded = json['_embedded'] as Map<String, dynamic>?;
    final mediaList = embedded?['wp:featuredmedia'] as List<dynamic>?;
    String? thumb;
    if (mediaList != null && mediaList.isNotEmpty) {
      final firstMedia = mediaList.first;
      if (firstMedia is Map<String, dynamic>) {
        thumb = firstMedia['source_url'] as String?;
      }
    }
    thumb ??= parsed.fallbackThumbnailUrl;

    final rawCategories = json['categories'] as List<dynamic>? ?? const [];
    final categories = rawCategories.whereType<int>().toList();

    return ComicPost(
      id: id,
      title: title,
      slug: json['slug'] as String? ?? '',
      url: json['link'] as String? ?? '$baseUrl/?p=$id',
      publishedAt: DateTime.tryParse(json['date'] as String? ?? '') ??
          DateTime.now(),
      thumbnailUrl: thumb,
      language: parsed.language,
      imageFormat: parsed.imageFormat,
      year: parsed.year,
      sizeLabel: parsed.sizeLabel,
      description: parsed.description,
      items: parsed.items,
      categories: categories,
    );
  }

  static String? _extractSlug(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    return segments.last;
  }

  @override
  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
