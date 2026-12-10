import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/submission_answer_model.dart';

import 'support/chat_harness.dart';

/// Product team (8 Dec): the quiz end has two tiers. The test course has 2
/// questions, so only all right counts as a good score here (the limit of "more
/// than 2" is tested in quiz_end_art_test.dart).
void main() {
  test('the end message and the picture follow the score', () async {
    final h = await ChatHarness.start();
    addTearDown(h.close);
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    h.controller.continueCheckpoint('video_reward');
    await h.until(() => h.has('AF-007'));
    await h.controller.submitAssignmentAnswer(
      SubmissionAnswer.image('p.jpg', bytes: Uint8List.fromList([1, 2, 3])),
    );
    await h.startQuiz();
    for (var i = 0; i < 2; i++) {
      await h.until(() => h.controller.isAwaitingInput);
      h.controller.submitQuizAnswer('1');
      await h.until(
        () => h.thread.where((m) => m.stepId == 'AF-QUIZ-FEEDBACK').length > i,
      );
    }
    await h.until(
      () => h.thread.any(
        (m) =>
            (m.text ?? '').contains('You are very smart') ||
            (m.text ?? '').contains('You gave your best'),
      ),
    );
    final right = h.thread
        .where((m) => m.stepId == 'AF-QUIZ-FEEDBACK')
        .where((m) => m.data['isCorrect'] == true)
        .length;
    final texts = h.thread.map((m) => m.text ?? '').toList();
    if (right == 2) {
      expect(texts.any((t) => t.contains('You are very smart')), isTrue);
      expect(h.has('QUIZ-COMPLETE-ART'), isTrue);
    } else {
      expect(texts.any((t) => t.contains('You gave your best')), isTrue);
      expect(texts.any((t) => t.contains('do better next time')), isTrue);
      expect(h.has('QUIZ-COMPLETE-ART'), isFalse, reason: 'no picture');
      expect(h.has('AF-011'), isFalse, reason: 'no plain card for a low score');
    }
  });
}
