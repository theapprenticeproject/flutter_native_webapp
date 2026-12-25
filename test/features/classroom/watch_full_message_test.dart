import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';
import 'dart:ui' show Locale;

import 'support/chat_harness.dart';

/// Product team (8 Dec, issue 14): after the first message and the video, TAP
/// Buddy writes (the typing dots) and then says the student must watch the whole
/// video to win points. The dots show for the typing pause (3 s in the app).
const _text = 'Champ watch the full video till end to win points 🪙';

void main() {
  test('the English and the Hindi text', () {
    expect(lookupAppLocalizations(const Locale('en')).chatWatchFull, _text);
    expect(
      lookupAppLocalizations(const Locale('hi')).chatWatchFull,
      'चैंप, पॉइंट्स 🪙 जीतने के लिए पूरा वीडियो 📹 अंत तक देखना',
    );
  });

  test('dots first, then the message, after the video card', () async {
    final h = await ChatHarness.start();
    addTearDown(h.close);
    h.controller.openVideo();
    expect(h.thread.any((m) => m.text == _text), isFalse, reason: 'not yet');
    await h.until(
      () => h.thread.any((m) => m.contentType == ClassChatContentType.loading),
    );
    await h.until(() => h.thread.any((m) => m.text == _text));
    final ids = h.thread.map((m) => m.stepId).toList();
    expect(ids.indexOf('AF-004') < ids.indexOf('SAY'), isTrue);
    expect(
      h.thread.any((m) => m.contentType == ClassChatContentType.loading),
      isFalse,
      reason: 'the dots are gone when the message is there',
    );
  });

  test('the video was watched before: no message', () async {
    final h = await ChatHarness.start();
    addTearDown(h.close);
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(h.thread.any((m) => m.text == _text), isFalse);
  });
}
