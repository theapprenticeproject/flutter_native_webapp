import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';

import 'support/chat_harness.dart';

/// The product team's new English copy (TAP_Buddy_Copy_Comparison.xlsx, sheet
/// "Updated Copy", 2026-12) that needs data or a flow, not only a new word.
void main() {
  Future<ChatHarness> postponedThenQuiz(int? sendPoints) async {
    final h = await ChatHarness.start(sendPoints: sendPoints);
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    h.controller.continueCheckpoint('video_reward');
    await h.until(() => h.has('AF-007'));
    h.controller.postponeSubmission(); // "I'll do it later"
    await h.startQuiz();
    for (var i = 0; i < 2; i++) {
      await h.until(() => h.controller.isAwaitingInput);
      h.controller.submitQuizAnswer('1');
      await h.until(
        () => h.thread.where((m) => m.stepId == 'AF-QUIZ-FEEDBACK').length > i,
      );
    }
    return h;
  }

  String? readyShare(ChatHarness h) => h.thread
      .where(
        (m) =>
            m.sender == ClassChatSender.bot &&
            ((m.text ?? '').contains('omplete your submission to earn')),
      )
      .map((m) => m.text)
      .firstOrNull;

  test('the ask to send says what was earned and what the work adds', () async {
    final h = await postponedThenQuiz(25);
    addTearDown(h.close);
    await h.until(() => readyShare(h) != null);
    final text = readyShare(h)!;
    expect(text, startsWith('Asha! You have earned '));
    expect(
      text,
      contains(
        ' points already, complete your submission to earn 25 more points🪙!',
      ),
    );
    expect(text, endsWith('Hurry Up ⏰⏰⏰'));
  });

  test('without the Worker\'s rule it does not make up the 25', () async {
    final h = await postponedThenQuiz(null);
    addTearDown(h.close);
    await h.until(() => readyShare(h) != null);
    final text = readyShare(h)!;
    expect(
      text,
      startsWith('Asha! Complete your submission to earn more points'),
    );
    expect(text, isNot(contains('25')));
  });

  test(
    'the work step names the student: "<name>, make your project..."',
    () async {
      final h = await ChatHarness.start();
      addTearDown(h.close);
      h.controller.openVideo();
      await h.controller.markVideoWatched();
      h.controller.continueCheckpoint('video_reward');
      await h.until(() => h.has('AF-006'));
      expect(
        h.thread.firstWhere((m) => m.stepId == 'AF-006').text,
        'Asha, make your project and send it here 👇',
      );
    },
  );
}
