import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../learner/learner_state_provider.dart';
import '../learning_progress/classroom_progress_stage.dart';
import '../learning_progress/home_dashboard_provider.dart';
import '../profile/profile_provider.dart';
import '../program_content/course_detail_model.dart';
import '../program_content/program_content_provider.dart';
import '../progress/progress_models.dart';
import '../submission/feedback_provider.dart';
import '../submission/feedback_state.dart';
import '../submission/submission_provider.dart';

/// The top of the Gallery: this activity and the student's own work.
class GalleryHeader {
  const GalleryHeader({
    required this.activityTitle,
    required this.shared,
    required this.ownWorkUrl,
    this.ownName,
    this.grade,
    this.quizQuestions = 0,
  });

  final String? activityTitle;

  /// The student has sent work for this activity.
  final bool shared;

  /// A link to the student's own work, when the Worker gave one.
  final String? ownWorkUrl;

  /// The student's own name and class, for the card of the student's work.
  final String? ownName;
  final String? grade;

  /// How many quiz questions this activity has (for its total points).
  final int quizQuestions;
}

/// The activity (unit) the student is on, or null with no course or no units.
final currentUnitProvider = FutureProvider.autoDispose<CourseUnitModel?>((
  ref,
) async {
  final profile = await ref.watch(activeProfileProvider.future);
  if (profile == null) throw const NoActiveProfileException();

  final state = await ref.watch(
    learnerStateDataProvider(profile.learnerId).future,
  );
  final course = state.enrollment?.course;
  if (course == null) return null;
  final units = (await ref.watch(
    courseDetailDataProvider(course).future,
  )).units;
  if (units.isEmpty) return null;

  final index = ClassroomProgressResolver.resolveUnitIndexForCourse(
    state.enrollment!,
    units,
  );
  return units[index];
});

/// The assignment of the current activity (the id the API calls
/// `assignment_id`). The Gallery asks for the valid work of this assignment, as
/// an example of what to make. Null when there is none.
final currentAssignmentIdProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final unit = await ref.watch(currentUnitProvider.future);
  final id = unit?.assignments.firstOrNull?.assignmentId;
  return id == null || id.isEmpty ? null : id;
});

final galleryHeaderProvider = FutureProvider.autoDispose<GalleryHeader>((
  ref,
) async {
  final profile = await ref.watch(activeProfileProvider.future);
  if (profile == null) throw const NoActiveProfileException();

  final unit = await ref.watch(currentUnitProvider.future);
  if (unit == null) {
    return const GalleryHeader(
      activityTitle: null,
      shared: false,
      ownWorkUrl: null,
    );
  }
  final assignmentId = unit.assignments.firstOrNull?.assignmentId ?? '';

  SubmissionInfo? latest;
  var known = true;
  try {
    latest = latestFor(
      assignmentId,
      await ref.read(submissionRepositoryProvider).list(),
    );
  } catch (_) {
    known = false;
  }
  // The Worker could not be reached: use the state saved on the phone.
  var shared = latest != null;
  if (!known && assignmentId.isNotEmpty) {
    final tracker = await ref.watch(feedbackTrackerProvider.future);
    final saved = tracker.cached(profile.learnerId, assignmentId)?.stage;
    shared = saved != null && saved != FeedbackStage.notSent;
  }

  return GalleryHeader(
    activityTitle: unit.name,
    shared: shared,
    ownWorkUrl: latest?.viewUrl,
    ownName: profile.studentName,
    grade: profile.grade,
    quizQuestions: unit.quiz?.questions.length ?? 0,
  );
});
