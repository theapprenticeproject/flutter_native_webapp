import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/models/submission_answer_model.dart';

import 'support/chat_harness.dart';

/// Figma M-C20: after the work, TAP Buddy says "Let's start the ... Quiz", the
/// student taps the "Quiz" button, their "Quiz" appears as a reply, the "Let's
/// begin" picture comes, and then the first question.
void main() {
  late ChatHarness h;
  setUp(() async => h = await ChatHarness.start());
  tearDown(() async => h.close());

  Future<void> toQuizStart() async {
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    h.controller.continueCheckpoint('video_reward');
    await h.until(() => h.has('AF-007'));
    await h.controller.submitAssignmentAnswer(
      SubmissionAnswer.image('p.jpg', bytes: Uint8List.fromList([1, 2, 3])),
    );
    await h.until(() => h.has('QUIZ-START'));
  }

  test('the start line and a "Quiz" button, and no question yet', () async {
    await toQuizStart();
    final button = h.thread.firstWhere((m) => m.stepId == 'QUIZ-START');
    expect(button.data['buttonLabel'], 'Quiz');
    expect(button.data['action'], 'quiz_start');
    expect(
      h.thread.any(
        (m) =>
            (m.text ?? '').contains('Quiz') && (m.text ?? '').contains('Let'),
      ),
      isTrue,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(h.has('AF-QUIZ-QUESTION'), isFalse, reason: 'it waits for the tap');
  });

  test(
    'the tap: the button goes, "Quiz" is the reply, the picture, the question',
    () async {
      await toQuizStart();
      h.controller.continueCheckpoint('quiz_start');
      expect(h.has('QUIZ-START'), isFalse);
      final reply = h.thread.firstWhere((m) => m.stepId == 'QUIZ-START-ECHO');
      expect(reply.sender, ClassChatSender.user);
      expect(reply.text, 'Quiz');
      final art = h.thread.firstWhere((m) => m.stepId == 'QUIZ-START-ART');
      expect(art.data['image'], 'assets/class-screen/lets_begin.png');
      expect(art.data['action'], 'quiz_begin_art'); // the picture-only bubble
      expect((art.data['buttonLabel'] as String?) ?? '', isEmpty);
      await h.until(() => h.has('AF-QUIZ-QUESTION'));
      final ids = h.thread.map((m) => m.stepId).toList();
      expect(
        ids.indexOf('QUIZ-START-ECHO') < ids.indexOf('QUIZ-START-ART') &&
            ids.indexOf('QUIZ-START-ART') < ids.indexOf('AF-QUIZ-QUESTION'),
        isTrue,
        reason: ids.join(', '),
      );
    },
  );

  test('a second tap does nothing', () async {
    await toQuizStart();
    h.controller.continueCheckpoint('quiz_start');
    h.controller.continueCheckpoint('quiz_start');
    expect(h.thread.where((m) => m.stepId == 'QUIZ-START-ECHO'), hasLength(1));
    await h.until(() => h.has('AF-QUIZ-QUESTION'));
    expect(h.thread.where((m) => m.stepId == 'AF-QUIZ-QUESTION'), hasLength(1));
  });

  test('"I\'ll do it later" on the work also gives the Quiz button', () async {
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    h.controller.continueCheckpoint('video_reward');
    await h.until(() => h.has('AF-007'));
    h.controller.postponeSubmission();
    await h.until(() => h.has('QUIZ-START'));
    expect(h.has('AF-QUIZ-QUESTION'), isFalse);
  });
}
