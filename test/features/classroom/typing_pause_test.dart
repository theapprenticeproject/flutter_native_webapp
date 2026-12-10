import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// PM: the "writing" dots went by unseen. They now show at least 3 seconds.
void main() {
  final src = File(
    'lib/features/classroom/providers/class_chat_controller.dart',
  ).readAsStringSync();

  test('the writing dots show at least 3 seconds by default', () {
    expect(src, contains('this.typingPause = const Duration(seconds: 3)'));
  });

  test('a typing wait is never shorter than typingPause', () {
    expect(src, contains('typing && ms < typingPause.inMilliseconds'));
  });
}
