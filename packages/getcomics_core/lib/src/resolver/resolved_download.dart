import 'dart:async';

import '../models/download_task.dart';

/// Factory creating a custom byte stream from [startOffset] (used e.g. for MEGA decryption).
typedef CustomByteStreamFactory = Stream<List<int>> Function(int startOffset);

/// Resolved direct download target and HTTP metadata.
class ResolvedDownload {
  const ResolvedDownload({
    required this.directUrl,
    this.fileName,
    this.contentLength,
    this.supportsRange = false,
    this.etag,
    this.lastModified,
    this.headers = const {},
    this.customStreamFactory,
  });

  final Uri directUrl;
  final String? fileName;
  final int? contentLength;
  final bool supportsRange;
  final String? etag;
  final String? lastModified;
  final Map<String, String> headers;
  final CustomByteStreamFactory? customStreamFactory;
}

/// Typed exception describing why a mirror failed to resolve or download.
class MirrorResolutionException implements Exception {
  const MirrorResolutionException({
    required this.reason,
    required this.message,
    this.httpStatus,
    this.resolvedUrl,
  });

  final MirrorFailureReason reason;
  final String message;
  final int? httpStatus;
  final String? resolvedUrl;

  @override
  String toString() =>
      'MirrorResolutionException(reason: ${reason.name}, status: $httpStatus, message: $message)';
}
