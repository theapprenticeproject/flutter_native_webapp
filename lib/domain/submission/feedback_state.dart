import '../progress/progress_models.dart';

/// Where the student's work stands (R-68, R-76, R-83).
enum FeedbackStage {
  /// No submission yet (never sent, or postponed).
  notSent,

  /// Sent, and no feedback yet: "I'm looking at your work, please wait". It
  /// stays like this however long it takes (the Figma has no "slow" text).
  waiting,

  /// Valid feedback: the Results step opens and so can the next unit.
  valid,

  /// Not valid. The student can send again, as often as needed: there is no
  /// limit on the number of attempts.
  notValid;

  /// The next unit opens only after valid feedback (R-83).
  bool get opensNextUnit => this == FeedbackStage.valid;
}

/// The stage for the newest submission of an assignment. A work is valid only
/// when [SubmissionInfo.isValid] (API contract, section 4). [now] is not used
/// any more (there is no slow state); callers still pass it.
FeedbackStage feedbackStage(SubmissionInfo? latest, {DateTime? now}) {
  if (latest == null) return FeedbackStage.notSent;
  if (latest.isPending) return FeedbackStage.waiting;
  if (latest.isValid) return FeedbackStage.valid;
  return FeedbackStage.notValid;
}

/// The newest attempt for [assignmentId] among [rows], or null.
SubmissionInfo? latestFor(String assignmentId, List<SubmissionInfo> rows) {
  SubmissionInfo? latest;
  for (final row in rows) {
    if (row.assignmentId != assignmentId) continue;
    if (latest == null ||
        (row.attemptNumber ?? 0) > (latest.attemptNumber ?? 0)) {
      latest = row;
    }
  }
  return latest;
}
