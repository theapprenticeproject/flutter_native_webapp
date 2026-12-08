import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/learning_progress/activity_cta.dart';
import 'package:tapapp/domain/learning_progress/activity_models.dart';
import 'package:tapapp/domain/submission/feedback_state.dart';

/// Product team (7 Dec, row 4): the button of the activity card changes with the
/// milestone: Start Activity, Share Submission, Start Quiz, Check Feedback,
/// Reshare Submission.
void main() {
  ActivityCta cta(LearningStage s, [FeedbackStage? f]) => activityCta(s, f);

  test('video not watched: Start Activity', () {
    expect(cta(LearningStage.startActivity), ActivityCta.start);
  });
  test('video watched, work not shared: Share Submission', () {
    expect(cta(LearningStage.sendProject), ActivityCta.shareSubmission);
  });
  test('work shared, quiz not done: Start Quiz', () {
    expect(cta(LearningStage.quizPending), ActivityCta.startQuiz);
  });
  test('all done, waiting for feedback: Check Feedback', () {
    expect(
      cta(LearningStage.submissionPending, FeedbackStage.waiting),
      ActivityCta.checkFeedback,
    );
  });
  test('feedback is valid: Check Feedback', () {
    expect(
      cta(LearningStage.feedbackReady, FeedbackStage.valid),
      ActivityCta.checkFeedback,
    );
  });
  test('all done, work not valid: Reshare Submission', () {
    expect(
      cta(LearningStage.feedbackReady, FeedbackStage.notValid),
      ActivityCta.reshareSubmission,
    );
  });
  test('unit completed: Start Activity (the next one)', () {
    expect(cta(LearningStage.completed), ActivityCta.start);
  });
}
