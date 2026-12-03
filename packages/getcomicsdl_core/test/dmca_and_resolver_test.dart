import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:getcomics_core/getcomics_core.dart';
import 'package:pointycastle/export.dart';
import 'package:test/test.dart';

void main() {
  group('MirrorResolvers & DMCA detection', () {
    late HttpServer server;
    late String baseUrl;
    late HttpClient client;

    final samplePayload = Uint8List.fromList(
      List<int>.generate(8192, (i) => (i * 31) & 0xff),
    );

    // Prepare synthetic MEGA key (32 bytes = [aesKey ^ secondHalf, nonce(8B), zero(8B)])
    final megaAesKey = Uint8List.fromList(List<int>.generate(16, (i) => i + 1));
    final megaNonce = Uint8List.fromList(List<int>.generate(8, (i) => i + 100));
    final megaRawKey = Uint8List(32)..setRange(16, 24, megaNonce);
    for (var i = 0; i < 16; i++) {
      megaRawKey[i] = megaAesKey[i] ^ megaRawKey[16 + i];
    }
    final megaKeyB64 = base64Url.encode(megaRawKey).replaceAll('=', '');
    final megaEncryptedPayload = MegaResolver.applyMegaCtrBlock(
      data: samplePayload,
      aesKey: megaAesKey,
      nonce: megaNonce,
      byteOffset: 0,
    );

    // Encrypt MEGA attributes JSON `MEGA{"n":"Mega Comic #1.cbz"}` using AES-128-CBC zero IV
    final attrPlain = utf8.encode('MEGA{"n":"Mega Comic #1.cbz"}');
    final paddedAttrLen = ((attrPlain.length + 15) ~/ 16) * 16;
    final attrPadded = Uint8List(paddedAttrLen)..setAll(0, attrPlain);
    final cbc = CBCBlockCipher(AESEngine())
      ..init(true, ParametersWithIV(KeyParameter(megaAesKey), Uint8List(16)));
    final attrEncrypted = Uint8List(paddedAttrLen);
    for (var o = 0; o < paddedAttrLen; o += 16) {
      cbc.processBlock(attrPadded, o, attrEncrypted, o);
    }
    final attrB64 = base64Url.encode(attrEncrypted).replaceAll('=', '');

    setUpAll(() async {
      client = HttpClient();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://127.0.0.1:${server.port}';

      server.listen((req) async {
        final path = Uri.decodeComponent(req.uri.path);
        if (path == '/dls/ok') {
          req.response.statusCode = 302;
          req.response.headers.set('Location', '$baseUrl/files/Batman%20001.cbz');
          await req.response.close();
          return;
        }
        if (path == '/files/Batman 001.cbz') {
          req.response.headers.set('Accept-Ranges', 'bytes');
          req.response.headers.set('ETag', '"etag-1"');
          req.response.headers.contentType = ContentType.binary;
          req.response.contentLength = samplePayload.length;
          if (req.method != 'HEAD') {
            req.response.add(samplePayload);
          }
          await req.response.close();
          return;
        }
        if (path == '/dmca/451') {
          req.response.statusCode = 451;
          req.response.write('Removed due to DMCA');
          await req.response.close();
          return;
        }
        if (path == '/dmca/200-html-trap') {
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.html;
          req.response.write(
            '<html><body><h1>File Removed for Violation (DMCA)</h1></body></html>',
          );
          await req.response.close();
          return;
        }
        if (path == '/api/file/pd_ok/info') {
          req.response.headers.contentType = ContentType.json;
          req.response.write(
            jsonEncode({'success': true, 'name': 'Pixel Comic.cbz', 'size': 8192}),
          );
          await req.response.close();
          return;
        }
        if (path == '/api/file/pd_ok') {
          req.response.headers.contentType = ContentType.binary;
          req.response.headers.set('Accept-Ranges', 'bytes');
          req.response.contentLength = samplePayload.length;
          if (req.method != 'HEAD') {
            req.response.add(samplePayload);
          }
          await req.response.close();
          return;
        }
        if (path == '/api/file/pd_dead/info') {
          req.response.statusCode = 404;
          req.response.headers.contentType = ContentType.json;
          req.response.write(
            jsonEncode({'success': false, 'value': 'file_not_found'}),
          );
          await req.response.close();
          return;
        }
        if (path == '/mediafire/ok') {
          req.response.headers.contentType = ContentType.html;
          req.response.write('''
<html><body>
<a id="downloadButton" href="$baseUrl/files/Batman%20001.cbz">Download</a>
</body></html>
''');
          await req.response.close();
          return;
        }
        if (path == '/mediafire/dmca') {
          req.response.headers.contentType = ContentType.html;
          req.response.write('''
<html><body><h2>File Removed for Violation</h2><p>DMCA takedown</p></body></html>
''');
          await req.response.close();
          return;
        }
        if (path == '/mega/cs') {
          final body = await utf8.decodeStream(req);
          final parsed = jsonDecode(body) as List<dynamic>;
          final pId = (parsed.first as Map<String, dynamic>)['p'] as String;
          req.response.headers.contentType = ContentType.json;
          if (pId == 'dmcaFile') {
            req.response.write('[-16]');
          } else {
            req.response.write(jsonEncode([
              {
                'g': '$baseUrl/mega/dl',
                's': megaEncryptedPayload.length,
                'at': attrB64,
              }
            ]));
          }
          await req.response.close();
          return;
        }
        if (path == '/mega/dl') {
          req.response.headers.contentType = ContentType.binary;
          req.response.contentLength = megaEncryptedPayload.length;
          req.response.add(megaEncryptedPayload);
          await req.response.close();
          return;
        }
        req.response.statusCode = 404;
        await req.response.close();
      });
    });

    tearDownAll(() async {
      client.close(force: true);
      await server.close(force: true);
    });

    test('DirectServerResolver follows 302 redirect and extracts filename/range', () async {
      final resolver = DirectServerResolver();
      final resolved = await resolver.resolve(
        MirrorLink(
          label: 'DOWNLOAD NOW',
          rawUrl: '$baseUrl/dls/ok',
          host: MirrorHost.mainServer,
          support: MirrorSupport.supported,
          defaultPriority: 0,
        ),
        client,
      );
      expect(resolved.fileName, 'Batman 001.cbz');
      expect(resolved.contentLength, samplePayload.length);
      expect(resolved.supportsRange, isTrue);
      expect(resolved.etag, '"etag-1"');
    });

    test('DMCA HTTP 451 and 200 text/html DMCA trap throw MirrorResolutionException', () async {
      final resolver = DirectServerResolver();
      await expectLater(
        resolver.resolve(
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/dmca/451',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
          client,
        ),
        throwsA(
          isA<MirrorResolutionException>().having(
            (e) => e.reason,
            'reason',
            MirrorFailureReason.dmcaOrRemoved,
          ),
        ),
      );

      await expectLater(
        resolver.resolve(
          MirrorLink(
            label: 'DOWNLOAD NOW',
            rawUrl: '$baseUrl/dmca/200-html-trap',
            host: MirrorHost.mainServer,
            support: MirrorSupport.supported,
            defaultPriority: 0,
          ),
          client,
        ),
        throwsA(
          isA<MirrorResolutionException>().having(
            (e) => e.reason,
            'reason',
            MirrorFailureReason.dmcaOrRemoved,
          ),
        ),
      );
    });

    test('PixeldrainResolver resolves info + download and detects 404', () async {
      final resolver = PixeldrainResolver(baseOrigin: baseUrl);
      final resolved = await resolver.resolve(
        MirrorLink(
          label: 'PIXELDRAIN',
          rawUrl: '$baseUrl/u/pd_ok',
          host: MirrorHost.pixeldrain,
          support: MirrorSupport.supported,
          defaultPriority: 2,
        ),
        client,
      );
      expect(resolved.fileName, 'Pixel Comic.cbz');
      expect(resolved.contentLength, 8192);
      expect(resolved.supportsRange, isTrue);

      await expectLater(
        resolver.resolve(
          MirrorLink(
            label: 'PIXELDRAIN',
            rawUrl: '$baseUrl/u/pd_dead',
            host: MirrorHost.pixeldrain,
            support: MirrorSupport.supported,
            defaultPriority: 2,
          ),
          client,
        ),
        throwsA(
          isA<MirrorResolutionException>().having(
            (e) => e.reason,
            'reason',
            MirrorFailureReason.notFound,
          ),
        ),
      );
    });

    test('MediaFireResolver extracts #downloadButton and detects DMCA page', () async {
      final resolver = MediaFireResolver();
      final resolved = await resolver.resolve(
        MirrorLink(
          label: 'MEDIAFIRE',
          rawUrl: '$baseUrl/mediafire/ok',
          host: MirrorHost.mediafire,
          support: MirrorSupport.supported,
          defaultPriority: 3,
        ),
        client,
      );
      expect(resolved.fileName, 'Batman 001.cbz');

      await expectLater(
        resolver.resolve(
          MirrorLink(
            label: 'MEDIAFIRE',
            rawUrl: '$baseUrl/mediafire/dmca',
            host: MirrorHost.mediafire,
            support: MirrorSupport.supported,
            defaultPriority: 3,
          ),
          client,
        ),
        throwsA(
          isA<MirrorResolutionException>().having(
            (e) => e.reason,
            'reason',
            MirrorFailureReason.dmcaOrRemoved,
          ),
        ),
      );
    });

    test('MegaResolver decrypts attributes & AES-128-CTR stream in Isolate and detects -16 DMCA', () async {
      final resolver = MegaResolver(apiEndpoint: '$baseUrl/mega/cs');
      final resolved = await resolver.resolve(
        MirrorLink(
          label: 'MEGA',
          rawUrl: 'https://mega.nz/file/okFile#$megaKeyB64',
          host: MirrorHost.mega,
          support: MirrorSupport.supported,
          defaultPriority: 4,
        ),
        client,
      );
      expect(resolved.fileName, 'Mega Comic #1.cbz');
      expect(resolved.contentLength, samplePayload.length);

      final decryptedChunks = <int>[];
      await for (final chunk in resolved.customStreamFactory!(0)) {
        decryptedChunks.addAll(chunk);
      }
      expect(
        sha256.convert(decryptedChunks).toString(),
        sha256.convert(samplePayload).toString(),
      );

      await expectLater(
        resolver.resolve(
          MirrorLink(
            label: 'MEGA',
            rawUrl: 'https://mega.nz/file/dmcaFile#$megaKeyB64',
            host: MirrorHost.mega,
            support: MirrorSupport.supported,
            defaultPriority: 4,
          ),
          client,
        ),
        throwsA(
          isA<MirrorResolutionException>().having(
            (e) => e.reason,
            'reason',
            MirrorFailureReason.dmcaOrRemoved,
          ),
        ),
      );
    });
  });
}
