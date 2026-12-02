import 'package:getcomics_core/getcomics_core.dart';
import 'package:test/test.dart';

void main() {
  group('PostLinkParser', () {
    test('parses single-file aio-button-center post and filters noise links', () {
      const html = '''
<h2>Free DC Comics Download</h2>
<p style="text-align: center;"><strong>Batman &#8211; Superman &#8211; World&#8217;s Finest #57</strong><br />
<strong>Language :</strong> English | <strong>Image Format :</strong> JPG | <strong>Year :</strong>&nbsp;2026 | <strong>Size :</strong> 70 MB</p>
<p style="text-align: center;"><div class="aio-button-center"><div class="aio-pulse"><a rel="nofollow" href="http://getcomics.org/dls/abc123" class="aio-red" title="DOWNLOAD NOW"><i class="glyphicons"></i>DOWNLOAD NOW</a></div></div>
<p style="text-align: center;"><div class="aio-button-center"><div class="aio-pulse"><a href="https://1024terabox.com/s/1wXpj706LyC6bAWU3dZM2aA" class="aio-blue" title="TERABOX">TERABOX</a></div></div>
<p style="text-align: center;"><div class="aio-button-center"><div class="aio-pulse"><a href="http://getcomics.org/dls/pd999" class="aio-orange" title="PIXELDRAIN">PIXELDRAIN</a></div></div>
<p style="text-align: center;"><div class="aio-button-center"><div class="aio-pulse"><a href="https://datanodes.to/skm6vdqbapgz/Batman.cbz" class="aio-green" title="DATANODES">DATANODES</a></div></div>
<p>Check our <a href="https://getcomics.info/how-to-download/">how-to download page</a> or use <a href="https://www.yacreader.com/downloads">YAC Reader</a>.</p>
''';

      final parsed = PostLinkParser.parse(
        postId: 411259,
        postTitle: 'Batman &#8211; Superman &#8211; World&#8217;s Finest #57 (2026)',
        htmlContent: html,
      );

      expect(parsed.language, 'English');
      expect(parsed.imageFormat, 'JPG');
      expect(parsed.year, '2026');
      expect(parsed.sizeLabel, '70 MB');
      expect(parsed.items, hasLength(1));

      final item = parsed.items.first;
      expect(item.mirrors.map((m) => m.host).toList(), [
        MirrorHost.mainServer,
        MirrorHost.pixeldrain,
        MirrorHost.dataNodes,
        MirrorHost.terabox,
      ]);
      expect(item.mirrors.first.isAutomaticallyDownloadable, isTrue);
      expect(item.mirrors.last.support, MirrorSupport.requiresLogin);
    });

    test('parses multi-file ul/li pack post into separate DownloadItems', () {
      const html = '''
<h2>Free DC Comic Download</h2>
<p style="text-align: center;"><strong>Charmed &#8211; Season 10 #1 &#8211; 20 + TPB Vol. 1 &#8211; 3 (2014-2016)<br />
Language :</strong> English | <strong>Year :</strong>&nbsp;2014-2016 | <strong>Size :</strong> 1.3 GB</p>
<ul>
<li>Charmed &#8211; Season 10 #1 &#8211; 10 (2014-2015) (325 MB)<strong> :</strong><br />
<strong><a rel="nofollow" href="http://getcomics.org/dls/part1"><span style="color: #ff0000;">Main Server</span></a> | <a href="https://1024terabox.com/s/tb1">TERABOX</a> | <a rel="nofollow" href="http://getcomics.org/dls/pd1">PIXELDRAIN</a></strong></li>
<li>Charmed &#8211; Season 10 #11 &#8211; 20 (2015-2016) (329 MB)<strong> :</strong><br />
<strong><a rel="nofollow" href="http://getcomics.org/dls/part2"><span style="color: #ff0000;">Main Server</span></a> | <a href="https://www.mediafire.com/file/mf123/charmed2.zip/file">MEDIAFIRE</a> | <a href="https://www43.zippyshare.com/v/abc/file.html">ZIPPYSHARE</a></strong></li>
</ul>
''';

      final parsed = PostLinkParser.parse(
        postId: 9001,
        postTitle: 'Charmed &#8211; Season 10 #1 &#8211; 20 + TPB Vol. 1 &#8211; 3',
        htmlContent: html,
      );

      expect(parsed.items, hasLength(2));
      expect(parsed.items[0].label, contains('Season 10 #1'));
      expect(parsed.items[0].sizeLabel, '325 MB');
      expect(parsed.items[0].mirrors.map((m) => m.host), [
        MirrorHost.mainServer,
        MirrorHost.pixeldrain,
        MirrorHost.terabox,
      ]);

      expect(parsed.items[1].label, contains('Season 10 #11'));
      expect(parsed.items[1].sizeLabel, '329 MB');
      expect(parsed.items[1].mirrors.map((m) => m.host), [
        MirrorHost.mainServer,
        MirrorHost.mediafire,
        MirrorHost.zippyshare,
      ]);
      expect(parsed.items[1].mirrors.last.support, MirrorSupport.deadHost);
    });

    test('parses sectioned aio-button-center groups for multi-part posts', () {
      const html = '''
<p><strong>Volume 1 (120 MB)</strong></p>
<div class="aio-button-center"><a href="http://getcomics.org/dls/v1">DOWNLOAD NOW</a></div>
<div class="aio-button-center"><a href="https://mega.nz/file/abc#key123">MEGA</a></div>
<p><strong>Volume 2 (140 MB)</strong></p>
<div class="aio-button-center"><a href="http://getcomics.org/dls/v2">DOWNLOAD NOW</a></div>
''';

      final parsed = PostLinkParser.parse(
        postId: 777,
        postTitle: 'Saga Compendium',
        htmlContent: html,
      );

      expect(parsed.items, hasLength(2));
      expect(parsed.items[0].label, 'Volume 1 (120 MB)');
      expect(parsed.items[0].sizeLabel, '120 MB');
      expect(parsed.items[0].mirrors.map((m) => m.host), [
        MirrorHost.mainServer,
        MirrorHost.mega,
      ]);
      expect(parsed.items[1].label, 'Volume 2 (140 MB)');
      expect(parsed.items[1].mirrors.single.rawUrl, 'http://getcomics.org/dls/v2');
    });
  });
}
