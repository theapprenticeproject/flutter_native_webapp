import '../submission/feedback_state.dart';
import 'activity_models.dart';

/// The button of the activity card (product team, 7 Dec): it follows the
/// milestone, so the student sees the next thing to do.
enum ActivityCta {
  start,
  shareSubmission,
  startQuiz,
  checkFeedback,
  reshareSubmission,
}

ActivityCta activityCta(LearningStage stage, FeedbackStage? feedback) =>
    switch (stage) {
      LearningStage.startActivity ||
      LearningStage.completed => ActivityCta.start,
      LearningStage.sendProject => ActivityCta.shareSubmission,
      LearningStage.quizPending => ActivityCta.startQuiz,
      LearningStage.submissionPending || LearningStage.feedbackReady =>
        feedback == FeedbackStage.notValid
            ? ActivityCta.reshareSubmission
            : ActivityCta.checkFeedback,
    };
