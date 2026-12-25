import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/progress/progress_models.dart';

import 'support/chat_harness.dart';

/// Product team (7 Dec, row 2): the points inside an activity start at 0 and go
/// up as the student finishes the video, the work and the quiz.
void main() {
  const rules = PointRules(
    video: 10,
    quizPerCorrect: 1,
    submissionFirstAttempt: 25,
    reviewValid: 10,
  );

  test('0 at the start, 10 after the video', () async {
    final h = await ChatHarness.start();
    addTearDown(h.close);
    expect(h.controller.activityPointsEarned(rules), 0);

    h.controller.openVideo();
    await h.controller.markVideoWatched();
    expect(h.controller.activityPointsEarned(rules), 10);
    expect(
      h.controller.activityPointsEarned(const PointRules()),
      isNull,
      reason: 'no rules: the screen shows the total',
    );
  });
}
