import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../api/wp_rest_data_source.dart';
import '../models/download_task.dart';
import 'dmca_detector.dart';
import 'resolved_download.dart';

/// Metadata result from following redirect hops and probing the final target.
class RedirectProbeResult {
  const RedirectProbeResult({
    required this.finalUri,
    required this.statusCode,
    required this.headers,
    this.bodySnippet,
  });

  final Uri finalUri;
  final int statusCode;
  final HttpHeaders headers;
  final String? bodySnippet;
}

/// Follows HTTP redirects manually while inspecting each hop and probing target headers.
class RedirectHelper {
  static final _redirectStatuses = {301, 302, 303, 307, 308};

  static Future<RedirectProbeResult> followAndProbe(
    HttpClient client,
    Uri initialUri, {
    Map<String, String> extraHeaders = const {},
    int maxHops = 10,
    bool stopAtThirdPartyHost = false,
  }) async {
    var current = initialUri;
    for (var hop = 0; hop <= maxHops; hop++) {
      var methodUsed = 'HEAD';
      final request = await client.openUrl('HEAD', current);
      _applyDefaultHeaders(request, current, extraHeaders);
      request.followRedirects = false;

      HttpClientResponse response = await request.close().timeout(
        const Duration(seconds: 20),
      );

      // Some servers reject HEAD with 405/403/501; fall back to a 1-byte Range GET.
      if (response.statusCode == 405 || response.statusCode == 501) {
        await response.drain<void>();
        methodUsed = 'GET';
        final getReq = await client.openUrl('GET', current);
        _applyDefaultHeaders(getReq, current, extraHeaders);
        getReq.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
        getReq.followRedirects = false;
        response = await getReq.close().timeout(const Duration(seconds: 20));
      }

      if (_redirectStatuses.contains(response.statusCode)) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        await response.drain<void>();
        if (location == null || location.isEmpty) {
          throw MirrorResolutionException(
            reason: MirrorFailureReason.networkError,
            httpStatus: response.statusCode,
            resolvedUrl: current.toString(),
            message: 'Empty redirect Location header',
          );
        }
        final next = current.resolve(location);
        current = next;
        if (stopAtThirdPartyHost && !_isGetComicsHost(next.host)) {
          return RedirectProbeResult(
            finalUri: next,
            statusCode: response.statusCode,
            headers: response.headers,
          );
        }
        continue;
      }

      String? snippet;
      final ct = response.headers.value(HttpHeaders.contentTypeHeader);
      if (response.statusCode >= 400 || DmcaDetector.isHtmlContentType(ct)) {
        if (methodUsed == 'HEAD') {
          await response.drain<void>();
          final getReq = await client.openUrl('GET', current);
          _applyDefaultHeaders(getReq, current, extraHeaders);
          getReq.followRedirects = false;
          final getRes =
              await getReq.close().timeout(const Duration(seconds: 15));
          final chunks = <int>[];
          await for (final chunk
              in getRes.timeout(const Duration(seconds: 10))) {
            chunks.addAll(chunk);
            if (chunks.length >= 16384) break;
          }
          if (chunks.isNotEmpty) {
            snippet = utf8.decode(chunks, allowMalformed: true);
          }
          return RedirectProbeResult(
            finalUri: current,
            statusCode: getRes.statusCode,
            headers: getRes.headers,
            bodySnippet: snippet,
          );
        } else {
          // Read up to 16 KB snippet for DMCA/anti-bot inspection if body is present (GET).
          final chunks = <int>[];
          await for (final chunk
              in response.timeout(const Duration(seconds: 10))) {
            chunks.addAll(chunk);
            if (chunks.length >= 16384) break;
          }
          if (chunks.isNotEmpty) {
            snippet = utf8.decode(chunks, allowMalformed: true);
          }
        }
      } else {
        await response.drain<void>();
      }

      return RedirectProbeResult(
        finalUri: current,
        statusCode: response.statusCode,
        headers: response.headers,
        bodySnippet: snippet,
      );
    }

    throw MirrorResolutionException(
      reason: MirrorFailureReason.networkError,
      resolvedUrl: current.toString(),
      message: 'Exceeded maximum redirect hops ($maxHops)',
    );
  }

  /// Fetches a full HTML page (for landing-page mirrors like MediaFire).
  static Future<(Uri, int, String, HttpHeaders)> fetchHtmlPage(
    HttpClient client,
    Uri initialUri, {
    Map<String, String> extraHeaders = const {},
    int maxHops = 10,
  }) async {
    var current = initialUri;
    for (var hop = 0; hop <= maxHops; hop++) {
      final request = await client.openUrl('GET', current);
      _applyDefaultHeaders(request, current, extraHeaders);
      request.followRedirects = false;

      final response =
          await request.close().timeout(const Duration(seconds: 25));
      if (_redirectStatuses.contains(response.statusCode)) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        await response.drain<void>();
        if (location == null || location.isEmpty) {
          throw MirrorResolutionException(
            reason: MirrorFailureReason.networkError,
            httpStatus: response.statusCode,
            resolvedUrl: current.toString(),
            message: 'Empty redirect Location',
          );
        }
        current = current.resolve(location);
        continue;
      }

      final bytes = <int>[];
      await for (final chunk in response.timeout(const Duration(seconds: 25))) {
        bytes.addAll(chunk);
        if (bytes.length > 2 * 1024 * 1024) break;
      }
      final body = utf8.decode(bytes, allowMalformed: true);
      return (current, response.statusCode, body, response.headers);
    }

    throw MirrorResolutionException(
      reason: MirrorFailureReason.networkError,
      resolvedUrl: current.toString(),
      message: 'Exceeded maximum redirect hops ($maxHops)',
    );
  }

  /// Parses filename from Content-Disposition or falls back to URI path segment.
  static String? extractFileName(HttpHeaders headers, Uri uri) {
    final cd = headers.value('content-disposition');
    if (cd != null) {
      final starMatch =
          RegExp(r"filename\*\s*=\s*(?:UTF-8''|utf-8'')?([^;\r\n]+)")
              .firstMatch(cd);
      if (starMatch != null) {
        final decoded =
            Uri.decodeComponent(starMatch.group(1)!.trim().replaceAll('"', ''));
        if (decoded.isNotEmpty) return decoded;
      }
      final normalMatch =
          RegExp(r'filename\s*=\s*"?([^";\r\n]+)"?').firstMatch(cd);
      if (normalMatch != null) {
        final val = normalMatch.group(1)!.trim();
        if (val.isNotEmpty) return val;
      }
    }
    if (uri.pathSegments.isNotEmpty) {
      final last = Uri.decodeComponent(uri.pathSegments.last);
      if (last.isNotEmpty && last != 'download' && last.contains('.')) {
        return last;
      }
    }
    return null;
  }

  /// Extracts exact total byte length from Content-Range (for 206) or Content-Length (for 200).
  static int? extractTotalLength(HttpHeaders headers, int statusCode) {
    if (statusCode == 206) {
      final cr = headers.value(HttpHeaders.contentRangeHeader);
      if (cr != null) {
        final match = RegExp(r'bytes\s+\d+-\d+/(\d+)').firstMatch(cr);
        if (match != null) {
          return int.tryParse(match.group(1)!);
        }
      }
    }
    final cl = headers.value(HttpHeaders.contentLengthHeader);
    if (cl != null) {
      final parsed = int.tryParse(cl.trim());
      if (parsed != null && parsed >= 0) return parsed;
    }
    return null;
  }

  static bool supportsByteRanges(HttpHeaders headers, int statusCode) {
    if (statusCode == 206) return true;
    final ar = headers.value(HttpHeaders.acceptRangesHeader)?.toLowerCase();
    return ar != null && ar.contains('bytes');
  }

  static bool _isGetComicsHost(String host) {
    final lower = host.toLowerCase();
    return lower == 'getcomics.org' ||
        lower.endsWith('.getcomics.org') ||
        lower == 'getcomics.info' ||
        lower.endsWith('.getcomics.info');
  }

  static void _applyDefaultHeaders(
    HttpClientRequest request,
    Uri uri,
    Map<String, String> extraHeaders,
  ) {
    request.headers.set(
      HttpHeaders.userAgentHeader,
      WpRestDataSource.defaultUserAgent,
    );
    if (_isGetComicsHost(uri.host)) {
      request.headers.set(HttpHeaders.refererHeader, 'https://getcomics.org/');
    }
    extraHeaders.forEach((k, v) => request.headers.set(k, v));
  }
}
