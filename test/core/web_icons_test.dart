import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// The product team's TAP Buddy icon pack (9 Dec). Every icon the page or the
/// manifest names must be in `web/`, at the size it says, and the app is called
/// "TAP Buddy" in the tab, the manifest and the app title.
void main() {
  final html = File('web/index.html').readAsStringSync();
  final manifest =
      jsonDecode(File('web/manifest.json').readAsStringSync())
          as Map<String, dynamic>;

  ({int w, int h}) pngSize(String path) {
    final b = File(path).readAsBytesSync();
    expect(b.sublist(1, 4), 'PNG'.codeUnits, reason: '$path is not a PNG');
    final d = ByteData.sublistView(Uint8List.fromList(b.sublist(16, 24)));
    return (w: d.getUint32(0), h: d.getUint32(4));
  }

  test('every icon link in index.html points to a file in web/', () {
    final links = RegExp(
      r'<link[^>]*rel="(?:icon|apple-touch-icon)"[^>]*href="([^"]+)"',
    ).allMatches(html).map((m) => m[1]!).toList();
    expect(links, isNotEmpty);
    for (final href in links) {
      expect(
        File('web/$href').existsSync(),
        isTrue,
        reason: '$href is missing',
      );
    }
    expect(
      links,
      containsAll(['favicon.ico', 'favicon.svg', 'apple-touch-icon.png']),
    );
  });

  test('the PNG links say the size the file really has', () {
    final re = RegExp(
      r'<link[^>]*type="image/png"[^>]*sizes="(\d+)x(\d+)"[^>]*href="([^"]+)"',
    );
    final found = re.allMatches(html).toList();
    expect(found.length, greaterThanOrEqualTo(3));
    for (final m in found) {
      final s = pngSize('web/${m[3]}');
      expect([s.w, s.h], [int.parse(m[1]!), int.parse(m[2]!)], reason: m[3]);
    }
  });

  test('the manifest names TAP Buddy and icons that exist, at their size', () {
    expect(manifest['name'], 'TAP Buddy');
    expect(manifest['short_name'], 'TAP Buddy');
    expect(manifest['theme_color'], '#082F34');
    final icons = (manifest['icons'] as List).cast<Map<String, dynamic>>();
    expect(icons.map((i) => i['sizes']), containsAll(['192x192', '512x512']));
    for (final i in icons) {
      final size = (i['sizes'] as String).split('x').map(int.parse).toList();
      final s = pngSize('web/${i['src']}');
      expect([s.w, s.h], size, reason: i['src'] as String);
      // The art runs to the edge of the picture: it would be cut in a mask.
      expect(i['purpose'], isNull, reason: 'not a maskable icon');
    }
  });

  test('the tab, the iPhone and the browser colour say TAP Buddy', () {
    expect(html, contains('<title>TAP Buddy</title>'));
    expect(
      html,
      contains('name="apple-mobile-web-app-title" content="TAP Buddy"'),
    );
    expect(html, contains('name="theme-color" content="#082F34"'));
  });

  test('the app title (it replaces the tab title in the browser) matches', () {
    final app = File('lib/app.dart').readAsStringSync();
    expect(app, contains("title: 'TAP Buddy'"));
    expect(app, isNot(contains('TAP Academy')));
  });

  test('the old Flutter icons are gone from web/', () {
    expect(File('web/favicon.png').existsSync(), isFalse);
    expect(Directory('web/icons').existsSync(), isFalse);
  });
}
