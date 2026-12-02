import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Figma M-F2-01: the card stack starts 16 under the header's divider (product
/// bug #54: "keep a 16px bottom padding on the header"). The body of Home had 38.
void main() {
  test('on a phone the Home body starts 16 under the header', () {
    final text = File(
      'lib/features/home/presentation/home_screen.dart',
    ).readAsStringSync();
    expect(
      RegExp(r'isWide \? 56 : 16').hasMatch(text),
      isTrue,
      reason: 'the top padding of the Home body on a phone is 16',
    );
  });
}
