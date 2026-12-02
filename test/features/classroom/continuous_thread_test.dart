import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/models/submission_answer_model.dart';

import 'support/chat_harness.dart';

/// Product feedback (2026-12): video, work and quiz are ONE conversation. No
/// Continue buttons between them, and the thread is never cleared.
void main() {
  late ChatHarness h;
  setUp(() async => h = await ChatHarness.start());
  tearDown(() async => h.close());

  bool hasButton() => h.thread.any(
    (m) =>
        m.contentType == ClassChatContentType.checkpoint &&
        ((m.data['buttonLabel'] as String?) ?? '').isNotEmpty,
  );

  test(
    'after the video the work step follows by itself, thread kept',
    () async {
      h.controller.openVideo();
      await h.controller.markVideoWatched();
      expect(h.recorder.calls, ['video']);
      await h.until(() => h.has('AF-007'));
      expect(h.has('AF-004'), isTrue, reason: 'the thread was cleared');
      expect(h.has('VIDEO-CHECKPOINT'), isTrue);
    },
  );

  test(
    'a failed video save stops the flow and shows the retry bubble',
    () async {
      h.recorder.failVideo = true;
      h.controller.openVideo();
      await h.controller.markVideoWatched();
      await Future<void>.delayed(const Duration(milliseconds: 3000));
      expect(h.has('ERROR'), isTrue);
      expect(h.has('AF-007'), isFalse, reason: 'went on without a saved video');
    },
  );

  test('work, then quiz, then the end: no button, no clearing', () async {
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    await h.until(() => h.has('AF-007'));
    await h.controller.submitAssignmentAnswer(
      SubmissionAnswer.image('p.jpg', bytes: Uint8List.fromList([1, 2, 3])),
    );
    await h.until(() => h.has('AF-QUIZ-QUESTION'));
    expect(h.has('AF-004'), isTrue, reason: 'the thread was cleared');
    expect(hasButton(), isFalse, reason: 'a Continue stands in the way');
    for (var i = 0; i < 2; i++) {
      await h.until(() => h.controller.isAwaitingInput);
      h.controller.submitQuizAnswer('1');
      await h.until(
        () => h.thread.where((m) => m.stepId == 'AF-QUIZ-FEEDBACK').length > i,
      );
    }
    await h.until(() => h.recorder.calls.contains('quiz'));
    expect(h.has('AF-004'), isTrue);
    expect(hasButton(), isFalse);
  });
}
