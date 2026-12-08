import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/submission_answer_model.dart';
import 'package:tapapp/features/classroom/presentation/widgets/confetti_burst.dart';

import 'support/chat_harness.dart';

/// Product team (8 Dec, issue 16): confetti falls at the end of each step
/// (Watch, Make, Quiz) and when the activity is done. It lasts 3 seconds.
void main() {
  Widget app({bool reduceMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: const Scaffold(body: ConfettiShower()),
    ),
  );

  testWidgets('it falls for 3 seconds, then is gone', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('confetti-shower')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2700));
    expect(find.byKey(const Key('confetti-shower')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400)); // past 3 s
    expect(find.byKey(const Key('confetti-shower')), findsNothing);
  });

  testWidgets('it does not catch taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            GestureDetector(onTap: () => taps++),
            const ConfettiShower(),
          ],
        ),
      ),
    );
    await tester.tapAt(const Offset(100, 100));
    expect(taps, 1);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('reduce motion: nothing falls', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('confetti-shower')), findsNothing);
  });

  test('the controller counts a celebration for each step done', () async {
    final h = await ChatHarness.start();
    addTearDown(h.close);
    expect(h.controller.celebrationCount, 0, reason: 'opening is not a win');
    h.controller.openVideo();
    await h.controller.markVideoWatched();
    expect(h.controller.celebrationCount, 1, reason: 'Watch is done');
    h.controller.continueCheckpoint('video_reward');
    await h.until(() => h.has('AF-007'));
    await h.controller.submitAssignmentAnswer(
      SubmissionAnswer.image('p.jpg', bytes: Uint8List.fromList([1, 2, 3])),
    );
    expect(h.controller.celebrationCount, 2, reason: 'Make is done');
    await h.startQuiz();
    for (var i = 0; i < 2; i++) {
      await h.until(() => h.controller.isAwaitingInput);
      h.controller.submitQuizAnswer('1');
      await h.until(
        () => h.thread.where((m) => m.stepId == 'AF-QUIZ-FEEDBACK').length > i,
      );
    }
    await h.until(
      () => h.thread.any((m) => (m.text ?? '').contains('questions correctly')),
    );
    expect(h.controller.celebrationCount, 3, reason: 'Quiz is done');
    // Then the "wait for your feedback" message comes: no second shower.
    await h.until(
      () => h.thread.any(
        (m) => (m.text ?? '').contains('Thanks for sending me your work'),
      ),
    );
    expect(h.controller.celebrationCount, 3, reason: 'waiting is not a win');
  });
}
