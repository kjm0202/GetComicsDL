import '../models/comic_post.dart';

/// Abstraction over GetComics search and post retrieval backends.
abstract interface class GetComicsDataSource {
  Future<SearchResultPage> search(
    String query, {
    int page = 1,
    int perPage = 20,
  });

  Future<ComicPost?> getPostById(int id);

  Future<ComicPost?> getPostByUrl(String url);

  void close();
}

/// Thrown when GetComics search/post retrieval fails.
class GetComicsApiException implements Exception {
  GetComicsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'GetComicsApiException(statusCode: $statusCode, message: $message)';
}
