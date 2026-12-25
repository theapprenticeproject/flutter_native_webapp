import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// WhatsApp's browser showed the app narrower, with bigger text (tracker #1).
/// The Flutter engine adds a viewport tag itself, but only after the script runs.
/// A static tag is there from the first byte, so the WebView lays the page out
/// the right way from the start. Pinch zoom stays on (maximum-scale 5, as the
/// engine's own tag), because users with weak eyes need it.
void main() {
  final html = File('web/index.html').readAsStringSync();

  test('index.html has a viewport tag for a phone', () {
    final tag = RegExp(r'<meta\s+name="viewport"\s+content="([^"]*)"');
    final content = tag.firstMatch(html)?.group(1) ?? '';
    expect(content, contains('width=device-width'));
    expect(content, contains('initial-scale=1.0'));
  });

  test('the viewport tag does not turn off zooming', () {
    expect(html, isNot(contains('user-scalable=no')));
    expect(html, isNot(contains('maximum-scale=1.0')));
  });
}
