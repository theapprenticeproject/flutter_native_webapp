import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/progress/progress_models.dart';

/// Product team (7 Dec, row 2): inside an activity the points start at 0 and grow
/// with each step: video 10, then the work sent +25 (35), then the valid review
/// and the quiz. Home keeps showing the total.
void main() {
  const rules = PointRules(
    video: 10,
    quizPerCorrect: 1,
    submissionFirstAttempt: 25,
    reviewValid: 10,
  );

  int? earned({
    bool video = false,
    bool work = false,
    bool valid = false,
    int quiz = 0,
    PointRules r = rules,
  }) => r.earned(
    videoDone: video,
    workSent: work,
    feedbackValid: valid,
    quizPoints: quiz,
  );

  test('nothing done: 0', () => expect(earned(), 0));
  test('video watched: 10', () => expect(earned(video: true), 10));
  test('then the work sent: 35', () {
    expect(earned(video: true, work: true), 35);
  });
  test('the quiz adds the points of the right answers', () {
    expect(earned(video: true, work: true, quiz: 4), 39);
  });
  test('a valid review adds its points', () {
    expect(earned(video: true, work: true, quiz: 4, valid: true), 49);
  });
  test('the quiz alone (work put off): its own points', () {
    expect(earned(video: true, quiz: 3), 13);
  });
  test('rules not known: null (the screen shows the total)', () {
    expect(earned(video: true, r: const PointRules()), isNull);
  });
}
