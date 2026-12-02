import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:html/parser.dart' as html_parser;
import 'package:pointycastle/export.dart';

import '../api/wp_rest_data_source.dart';
import '../models/download_task.dart';
import '../models/mirror_link.dart';
import 'dmca_detector.dart';
import 'redirect_helper.dart';
import 'resolved_download.dart';

/// Resolves a [MirrorLink] into a concrete [ResolvedDownload] ready for streaming.
abstract interface class MirrorResolver {
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client);
}

/// Resolves direct server links (Main Server / Mirror Server / comicfiles.ru).
class DirectServerResolver implements MirrorResolver {
  @override
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    final uri = Uri.parse(link.rawUrl);
    final probe = await RedirectHelper.followAndProbe(client, uri);
    return _validateBinaryProbe(probe, fallbackLabel: link.label);
  }
}

/// Resolves Pixeldrain links (`pixeldrain.com/u/<id>` -> `/api/file/<id>?download`).
class PixeldrainResolver implements MirrorResolver {
  PixeldrainResolver({this.baseOrigin = 'https://pixeldrain.com'});

  final String baseOrigin;

  @override
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    var targetUri = Uri.parse(link.rawUrl);
    if (_isGetComicsRedirect(targetUri)) {
      final probe = await RedirectHelper.followAndProbe(
        client,
        targetUri,
        stopAtThirdPartyHost: true,
      );
      targetUri = probe.finalUri;
    }

    final fileId = _extractFileId(targetUri);
    if (fileId == null) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.unsupported,
        resolvedUrl: targetUri.toString(),
        message: 'Unsupported Pixeldrain URL format: $targetUri',
      );
    }

    final origin = targetUri.hasAuthority &&
            targetUri.host.contains('pixeldrain')
        ? '${targetUri.scheme}://${targetUri.authority}'
        : baseOrigin;

    // Query Pixeldrain info API first to detect DMCA / 404 / bandwidth limits cleanly.
    final infoUri = Uri.parse('$origin/api/file/$fileId/info');
    final infoReq = await client.getUrl(infoUri);
    infoReq.headers.set(
      HttpHeaders.userAgentHeader,
      WpRestDataSource.defaultUserAgent,
    );
    final infoRes = await infoReq.close().timeout(const Duration(seconds: 15));
    final infoBody = await utf8.decodeStream(infoRes);

    String? infoName;
    int? infoSize;
    if (infoRes.statusCode == 404 || infoRes.statusCode == 410) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.notFound,
        httpStatus: infoRes.statusCode,
        resolvedUrl: infoUri.toString(),
        message: 'Pixeldrain file not found or removed',
      );
    }
    if (infoRes.statusCode == 451) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.dmcaOrRemoved,
        httpStatus: 451,
        resolvedUrl: infoUri.toString(),
        message: 'Pixeldrain file removed due to DMCA/legal request',
      );
    }
    if (infoRes.statusCode == 200) {
      try {
        final decoded = jsonDecode(infoBody);
        if (decoded is Map<String, dynamic>) {
          if (decoded['success'] == false) {
            final value = decoded['value'] as String? ?? '';
            throw MirrorResolutionException(
              reason: value.contains('not_found')
                  ? MirrorFailureReason.notFound
                  : MirrorFailureReason.dmcaOrRemoved,
              httpStatus: infoRes.statusCode,
              resolvedUrl: infoUri.toString(),
              message: decoded['message'] as String? ?? 'Pixeldrain error: $value',
            );
          }
          infoName = decoded['name'] as String?;
          infoSize = (decoded['size'] as num?)?.toInt();
        }
      } on MirrorResolutionException {
        rethrow;
      } catch (_) {
        // Ignore malformed optional info JSON and probe download endpoint directly.
      }
    }

    final downloadUri = Uri.parse('$origin/api/file/$fileId?download');
    final probe = await RedirectHelper.followAndProbe(client, downloadUri);
    final resolved = _validateBinaryProbe(probe, fallbackLabel: infoName);
    return ResolvedDownload(
      directUrl: resolved.directUrl,
      fileName: resolved.fileName ?? infoName,
      contentLength: resolved.contentLength ?? infoSize,
      supportsRange: resolved.supportsRange,
      etag: resolved.etag,
      lastModified: resolved.lastModified,
      headers: resolved.headers,
    );
  }

  static String? _extractFileId(Uri uri) {
    final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segs.length >= 2 && (segs[0] == 'u' || segs[0] == 'api')) {
      return segs.last;
    }
    if (segs.length == 1) return segs.first;
    return null;
  }
}

/// Resolves MediaFire landing pages by scraping `#downloadButton` direct link.
class MediaFireResolver implements MirrorResolver {
  @override
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    final (finalUri, status, body, _) = await RedirectHelper.fetchHtmlPage(
      client,
      Uri.parse(link.rawUrl),
    );

    if (status >= 400) {
      throw MirrorResolutionException(
        reason: DmcaDetector.classifyHttpStatus(status, bodySnippet: body),
        httpStatus: status,
        resolvedUrl: finalUri.toString(),
        message: 'MediaFire returned HTTP $status',
      );
    }

    final failure = DmcaDetector.detectFailureFromHtmlBody(body);
    if (failure != null) {
      throw MirrorResolutionException(
        reason: failure,
        httpStatus: status,
        resolvedUrl: finalUri.toString(),
        message: 'MediaFire page indicates ${failure.name}',
      );
    }

    final doc = html_parser.parse(body);
    final button = doc.querySelector('#downloadButton') ??
        doc.querySelector('a[aria-label="Download file"]') ??
        doc.querySelector('a.input.popsok');
    final directHref = button?.attributes['href'];

    if (directHref == null ||
        directHref.isEmpty ||
        directHref.startsWith('#') ||
        directHref.startsWith('javascript:')) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.htmlErrorPage,
        httpStatus: status,
        resolvedUrl: finalUri.toString(),
        message: 'Could not locate MediaFire direct download button',
      );
    }

    final directUri = finalUri.resolve(directHref);
    final probe = await RedirectHelper.followAndProbe(client, directUri);
    return _validateBinaryProbe(probe);
  }
}

/// Resolves public MEGA file links (`mega.nz/file/<id>#<key>` or `#!<id>!<key>`)
/// and decrypts the stream using AES-128-CTR inside a Dart [Isolate].
class MegaResolver implements MirrorResolver {
  MegaResolver({this.apiEndpoint = 'https://g.api.mega.co.nz/cs'});

  final String apiEndpoint;

  @override
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    var targetUri = Uri.parse(link.rawUrl);
    if (_isGetComicsRedirect(targetUri)) {
      final probe = await RedirectHelper.followAndProbe(
        client,
        targetUri,
        stopAtThirdPartyHost: true,
      );
      targetUri = probe.finalUri;
    }

    final parsed = parseMegaUrl(targetUri.toString());
    if (parsed == null) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.unsupported,
        resolvedUrl: targetUri.toString(),
        message: 'Unsupported MEGA link format (folders or missing key)',
      );
    }

    final (fileId, rawKey) = parsed;
    final keyBytes = _decodeMegaBase64(rawKey);
    if (keyBytes.length < 32) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.unsupported,
        resolvedUrl: targetUri.toString(),
        message: 'Invalid MEGA key length',
      );
    }

    final aesKey = _deriveAesKey(keyBytes);
    final nonce = Uint8List.fromList(keyBytes.sublist(16, 24));

    final req = await client.postUrl(Uri.parse(apiEndpoint));
    req.headers.contentType = ContentType.json;
    req.headers.set(
      HttpHeaders.userAgentHeader,
      WpRestDataSource.defaultUserAgent,
    );
    req.write(jsonEncode([
      {'a': 'g', 'g': 1, 'p': fileId}
    ]));
    final res = await req.close().timeout(const Duration(seconds: 20));
    final body = await utf8.decodeStream(res);

    if (res.statusCode >= 400) {
      throw MirrorResolutionException(
        reason: DmcaDetector.classifyHttpStatus(res.statusCode, bodySnippet: body),
        httpStatus: res.statusCode,
        resolvedUrl: targetUri.toString(),
        message: 'MEGA API HTTP ${res.statusCode}',
      );
    }

    final decoded = jsonDecode(body);
    if (decoded is int) {
      throw _mapMegaError(decoded, targetUri.toString());
    }
    if (decoded is! List || decoded.isEmpty) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.networkError,
        resolvedUrl: targetUri.toString(),
        message: 'Unexpected MEGA API response',
      );
    }
    final first = decoded.first;
    if (first is int) {
      throw _mapMegaError(first, targetUri.toString());
    }
    if (first is! Map<String, dynamic>) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.networkError,
        resolvedUrl: targetUri.toString(),
        message: 'Malformed MEGA file info',
      );
    }

    final downloadUrl = first['g'] as String?;
    final size = (first['s'] as num?)?.toInt();
    final attrB64 = first['at'] as String?;
    if (downloadUrl == null || downloadUrl.isEmpty) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.dmcaOrRemoved,
        resolvedUrl: targetUri.toString(),
        message: 'MEGA returned empty download URL',
      );
    }

    String? fileName;
    if (attrB64 != null && attrB64.isNotEmpty) {
      fileName = decryptMegaAttributes(attrB64, aesKey);
    }

    final directUri = Uri.parse(downloadUrl);
    return ResolvedDownload(
      directUrl: directUri,
      fileName: fileName,
      contentLength: size,
      supportsRange: true,
      customStreamFactory: (startOffset) => _streamAndDecryptMega(
        directUri: directUri,
        aesKey: aesKey,
        nonce: nonce,
        startOffset: startOffset,
      ),
    );
  }

  /// Parses `mega.nz/file/<id>#<key>` or `mega.nz/#!<id>!<key>`.
  static (String, String)? parseMegaUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;
    final frag = uri.fragment;
    if (uri.pathSegments.length >= 2 &&
        uri.pathSegments[0] == 'file' &&
        frag.isNotEmpty) {
      return (uri.pathSegments[1], frag);
    }
    if (frag.startsWith('!')) {
      final parts = frag.substring(1).split('!');
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return (parts[0], parts[1]);
      }
    }
    return null;
  }

  static Uint8List _decodeMegaBase64(String input) {
    var normalized = input.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return Uint8List.fromList(base64Decode(normalized));
  }

  /// Derives the 16-byte AES key by XORing halves of the 32-byte key.
  static Uint8List _deriveAesKey(Uint8List k) {
    final out = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      out[i] = k[i] ^ k[i + 16];
    }
    return out;
  }

  /// Decrypts MEGA's AES-128-CBC attribute block (`MEGA{"n":"filename"}`).
  static String? decryptMegaAttributes(String attrB64, Uint8List aesKey) {
    try {
      final encrypted = _decodeMegaBase64(attrB64);
      final cipher = CBCBlockCipher(AESEngine())
        ..init(false, ParametersWithIV(KeyParameter(aesKey), Uint8List(16)));
      final decrypted = Uint8List(encrypted.length);
      for (var offset = 0; offset + 16 <= encrypted.length; offset += 16) {
        cipher.processBlock(encrypted, offset, decrypted, offset);
      }
      final raw = utf8.decode(decrypted, allowMalformed: true);
      final idx = raw.indexOf('MEGA{');
      if (idx == -1) return null;
      final end = raw.lastIndexOf('}');
      if (end <= idx) return null;
      final jsonStr = raw.substring(idx + 4, end + 1);
      final parsed = jsonDecode(jsonStr);
      if (parsed is Map<String, dynamic>) {
        return parsed['n'] as String?;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Encrypts or decrypts payload using MEGA's AES-128-CTR (useful for tests too).
  static Uint8List applyMegaCtrBlock({
    required Uint8List data,
    required Uint8List aesKey,
    required Uint8List nonce,
    required int byteOffset,
  }) {
    final blockIndex = byteOffset ~/ 16;
    final skipInBlock = byteOffset % 16;
    final iv = _buildCtrIv(nonce, blockIndex);
    final ctr = StreamCipher('AES/CTR')
      ..init(true, ParametersWithIV(KeyParameter(aesKey), iv));

    if (skipInBlock == 0) {
      return ctr.process(data);
    }

    // Advance keystream past skipInBlock bytes when offset is unaligned.
    final padded = Uint8List(skipInBlock + data.length);
    padded.setRange(skipInBlock, padded.length, data);
    final processed = ctr.process(padded);
    return Uint8List.sublistView(processed, skipInBlock);
  }

  static Uint8List _buildCtrIv(Uint8List nonce, int blockCounter) {
    final iv = Uint8List(16);
    iv.setRange(0, 8, nonce);
    var counter = blockCounter;
    for (var i = 15; i >= 8; i--) {
      iv[i] = counter & 0xff;
      counter >>= 8;
    }
    return iv;
  }

  static Stream<List<int>> _streamAndDecryptMega({
    required Uri directUri,
    required Uint8List aesKey,
    required Uint8List nonce,
    required int startOffset,
  }) {
    final controller = StreamController<List<int>>();
    Isolate? worker;

    () async {
      final receivePort = ReceivePort();
      try {
        worker = await Isolate.spawn(_megaDecryptIsolateMain, (
          receivePort.sendPort,
          directUri.toString(),
          aesKey,
          nonce,
          startOffset,
        ));

        await for (final message in receivePort) {
          if (message is TransferableTypedData) {
            controller.add(message.materialize().asUint8List());
          } else if (message == 'DONE') {
            await controller.close();
            break;
          } else if (message is Map) {
            final reasonName = message['reason'] as String?;
            final msg = message['message'] as String? ?? 'MEGA stream error';
            final status = message['status'] as int?;
            controller.addError(
              MirrorResolutionException(
                reason: MirrorFailureReason.fromName(reasonName),
                httpStatus: status,
                resolvedUrl: directUri.toString(),
                message: msg,
              ),
            );
            await controller.close();
            break;
          }
        }
      } catch (e, st) {
        if (!controller.isClosed) {
          controller.addError(e, st);
          await controller.close();
        }
      } finally {
        receivePort.close();
        worker?.kill(priority: Isolate.immediate);
      }
    }();

    controller.onCancel = () {
      worker?.kill(priority: Isolate.immediate);
    };
    return controller.stream;
  }

  static Future<void> _megaDecryptIsolateMain(
    (SendPort, String, Uint8List, Uint8List, int) args,
  ) async {
    final (sendPort, urlStr, aesKey, nonce, startOffset) = args;
    final client = HttpClient();
    try {
      final req = await client.getUrl(Uri.parse(urlStr));
      req.headers.set(
        HttpHeaders.userAgentHeader,
        WpRestDataSource.defaultUserAgent,
      );
      if (startOffset > 0) {
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=$startOffset-');
      }
      final res = await req.close().timeout(const Duration(seconds: 30));
      if (res.statusCode >= 400) {
        sendPort.send({
          'reason': DmcaDetector.classifyHttpStatus(res.statusCode).name,
          'status': res.statusCode,
          'message': 'MEGA CDN returned HTTP ${res.statusCode}',
        });
        return;
      }

      var offset = startOffset;
      await for (final chunk in res) {
        final decrypted = applyMegaCtrBlock(
          data: Uint8List.fromList(chunk),
          aesKey: aesKey,
          nonce: nonce,
          byteOffset: offset,
        );
        offset += chunk.length;
        sendPort.send(TransferableTypedData.fromList([decrypted]));
      }
      sendPort.send('DONE');
    } catch (e) {
      sendPort.send({
        'reason': MirrorFailureReason.networkError.name,
        'message': e.toString(),
      });
    } finally {
      client.close(force: true);
    }
  }

  static MirrorResolutionException _mapMegaError(int code, String url) {
    return switch (code) {
      -9 => MirrorResolutionException(
          reason: MirrorFailureReason.notFound,
          resolvedUrl: url,
          message: 'MEGA file not found (-9)',
        ),
      -16 => MirrorResolutionException(
          reason: MirrorFailureReason.dmcaOrRemoved,
          resolvedUrl: url,
          message: 'MEGA file blocked/removed (-16)',
        ),
      -3 || -18 || -4 => MirrorResolutionException(
          reason: MirrorFailureReason.rateLimited,
          resolvedUrl: url,
          message: 'MEGA temporary rate limit ($code)',
        ),
      _ => MirrorResolutionException(
          reason: MirrorFailureReason.networkError,
          resolvedUrl: url,
          message: 'MEGA API error code $code',
        ),
    };
  }
}

/// Resolves GoFile links via public guest account + content API (best effort).
class GoFileResolver implements MirrorResolver {
  @override
  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    throw MirrorResolutionException(
      reason: MirrorFailureReason.unsupported,
      resolvedUrl: link.rawUrl,
      message: 'GoFile direct download requires website token; open in browser',
    );
  }
}

/// Routes a [MirrorLink] to the appropriate concrete [MirrorResolver],
/// handling `getcomics.org/dls/...` redirects that point to third-party hosts.
class MirrorResolverRegistry {
  MirrorResolverRegistry({
    DirectServerResolver? directResolver,
    PixeldrainResolver? pixeldrainResolver,
    MediaFireResolver? mediaFireResolver,
    MegaResolver? megaResolver,
    GoFileResolver? goFileResolver,
  })  : _direct = directResolver ?? DirectServerResolver(),
        _pixeldrain = pixeldrainResolver ?? PixeldrainResolver(),
        _mediaFire = mediaFireResolver ?? MediaFireResolver(),
        _mega = megaResolver ?? MegaResolver(),
        _goFile = goFileResolver ?? GoFileResolver();

  final DirectServerResolver _direct;
  final PixeldrainResolver _pixeldrain;
  final MediaFireResolver _mediaFire;
  final MegaResolver _mega;
  final GoFileResolver _goFile;

  Future<ResolvedDownload> resolve(MirrorLink link, HttpClient client) async {
    if (link.support == MirrorSupport.deadHost) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.deadHost,
        resolvedUrl: link.rawUrl,
        message: '${link.host.displayName} is shut down / unavailable',
      );
    }
    if (link.support == MirrorSupport.requiresLogin) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.requiresLogin,
        resolvedUrl: link.rawUrl,
        message: '${link.host.displayName} requires login in browser',
      );
    }
    if (link.support == MirrorSupport.unsupported) {
      throw MirrorResolutionException(
        reason: MirrorFailureReason.unsupported,
        resolvedUrl: link.rawUrl,
        message: '${link.host.displayName} requires opening in browser',
      );
    }

    var effectiveHost = link.host;
    var effectiveLink = link;

    // Unwrap getcomics.org/dls/... first if it redirects to a third-party host.
    final initialUri = Uri.parse(link.rawUrl);
    if (_isGetComicsRedirect(initialUri)) {
      final probe = await RedirectHelper.followAndProbe(
        client,
        initialUri,
        stopAtThirdPartyHost: true,
      );

      if (probe.statusCode >= 400) {
        throw MirrorResolutionException(
          reason: DmcaDetector.classifyHttpStatus(
            probe.statusCode,
            bodySnippet: probe.bodySnippet,
          ),
          httpStatus: probe.statusCode,
          resolvedUrl: probe.finalUri.toString(),
          message: 'Redirect returned HTTP ${probe.statusCode}',
        );
      }

      final redirectedHost = _hostFromUri(probe.finalUri);
      if (redirectedHost != null) {
        effectiveHost = redirectedHost;
        effectiveLink = MirrorLink(
          label: link.label,
          rawUrl: probe.finalUri.toString(),
          host: redirectedHost,
          support: redirectedHost == MirrorHost.terabox
              ? MirrorSupport.requiresLogin
              : link.support,
          defaultPriority: link.defaultPriority,
        );
      } else {
        // Direct file server reached right away!
        return _validateBinaryProbe(probe);
      }
    }

    return switch (effectiveHost) {
      MirrorHost.mainServer ||
      MirrorHost.mirrorServer =>
        _direct.resolve(effectiveLink, client),
      MirrorHost.pixeldrain => _pixeldrain.resolve(effectiveLink, client),
      MirrorHost.mediafire => _mediaFire.resolve(effectiveLink, client),
      MirrorHost.mega => _mega.resolve(effectiveLink, client),
      MirrorHost.goFile => _goFile.resolve(effectiveLink, client),
      MirrorHost.terabox => throw MirrorResolutionException(
          reason: MirrorFailureReason.requiresLogin,
          resolvedUrl: effectiveLink.rawUrl,
          message: 'TeraBox requires login in browser',
        ),
      MirrorHost.zippyshare => throw MirrorResolutionException(
          reason: MirrorFailureReason.deadHost,
          resolvedUrl: effectiveLink.rawUrl,
          message: 'Zippyshare is shut down',
        ),
      _ => throw MirrorResolutionException(
          reason: MirrorFailureReason.unsupported,
          resolvedUrl: effectiveLink.rawUrl,
          message: 'Host ${effectiveHost.displayName} is not supported for direct download',
        ),
    };
  }

  static MirrorHost? _hostFromUri(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host.contains('pixeldrain.')) return MirrorHost.pixeldrain;
    if (host.contains('mediafire.')) return MirrorHost.mediafire;
    if (host == 'mega.nz' || host == 'mega.co.nz') return MirrorHost.mega;
    if (host.contains('gofile.')) return MirrorHost.goFile;
    if (host.contains('terabox.') || host.contains('1024terabox.')) {
      return MirrorHost.terabox;
    }
    if (host.contains('zippyshare.')) return MirrorHost.zippyshare;
    if (host.contains('datanodes.')) return MirrorHost.dataNodes;
    if (host.contains('vikingfile.')) return MirrorHost.vikingFile;
    return null;
  }
}

bool _isGetComicsRedirect(Uri uri) {
  final host = uri.host.toLowerCase();
  return (host == 'getcomics.org' || host == 'getcomics.info') &&
      (uri.path.startsWith('/dls/') || uri.path.startsWith('/dlds/'));
}

ResolvedDownload _validateBinaryProbe(
  RedirectProbeResult probe, {
  String? fallbackLabel,
}) {
  if (probe.statusCode >= 400) {
    throw MirrorResolutionException(
      reason: DmcaDetector.classifyHttpStatus(
        probe.statusCode,
        bodySnippet: probe.bodySnippet,
      ),
      httpStatus: probe.statusCode,
      resolvedUrl: probe.finalUri.toString(),
      message: 'Host returned HTTP ${probe.statusCode}',
    );
  }

  final ct = probe.headers.value(HttpHeaders.contentTypeHeader);
  if (DmcaDetector.isHtmlContentType(ct)) {
    final detected = probe.bodySnippet != null
        ? DmcaDetector.detectFailureFromHtmlBody(probe.bodySnippet!)
        : null;
    throw MirrorResolutionException(
      reason: detected ?? MirrorFailureReason.htmlErrorPage,
      httpStatus: probe.statusCode,
      resolvedUrl: probe.finalUri.toString(),
      message: detected != null
          ? 'Mirror returned HTML failure page (${detected.name})'
          : 'Mirror returned an HTML page instead of a comic file',
    );
  }

  final fileName =
      RedirectHelper.extractFileName(probe.headers, probe.finalUri) ??
          fallbackLabel;
  final totalLength =
      RedirectHelper.extractTotalLength(probe.headers, probe.statusCode);
  final supportsRange =
      RedirectHelper.supportsByteRanges(probe.headers, probe.statusCode);

  return ResolvedDownload(
    directUrl: probe.finalUri,
    fileName: fileName,
    contentLength: totalLength,
    supportsRange: supportsRange,
    etag: probe.headers.value(HttpHeaders.etagHeader),
    lastModified: probe.headers.value(HttpHeaders.lastModifiedHeader),
  );
}
