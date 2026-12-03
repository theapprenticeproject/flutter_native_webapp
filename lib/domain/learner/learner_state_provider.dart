import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'learner_state_model.dart';
import 'learner_state_repository.dart';
import '../../core/network/http_client_provider.dart';
import '../../core/cache/local_cache_provider.dart';
import '../progress/progress_provider.dart';
import '../program_content/bundled_course.dart';
import '../program_content/program_content_provider.dart';

final learnerStateRepositoryProvider = FutureProvider<LearnerStateRepository>((
  ref,
) async {
  final localCache = await ref.watch(localCacheProvider.future);
  return LearnerStateRepository(
    ref.watch(httpClientProvider),
    localCache,
    progress: ref.watch(progressRepositoryProvider),
    resolveCourse: (serverCourseId) async {
      final content = await ref.read(programContentRepositoryProvider.future);
      final courses = await content.fetchCourseIndex();
      return resolveBundledCourse(serverCourseId, courses.map((c) => c.id));
    },
  );
});

/// How long a screen waits for the Worker's points before it shows what the
/// phone saved. A later answer is shown when it arrives.
final syncWaitProvider = Provider<Duration>((_) => const Duration(seconds: 3));

/// Learners whose late Worker answer was just shown. The next read of that
/// learner takes the saved state and does not ask the Worker again.
final _lateAnswerShown = <String>{};

final learnerStateDataProvider = FutureProvider.autoDispose
    .family<LearnerStateModel, String>((ref, learnerId) async {
      // Keep the answer for the whole session (until the page is reloaded), also
      // when the student leaves the screen. Home, Me and Gallery all read it,
      // and every new read calls `sync`, a route the Worker limits. The state
      // changes only through the student's own steps (they call
      // `ref.invalidate`), pull to refresh, or a new profile.
      // shortcut: a change made on the server side (a grader's points) shows
      // after the next reload or pull to refresh, not by itself. Add a cheap
      // check (`sync` with `last_updated`) if that is too late.
      ref.keepAlive();
      var alive = true;
      ref.onDispose(() => alive = false);
      final repository = await ref.watch(learnerStateRepositoryProvider.future);
      var state = await repository.readCached(learnerId);
      if (state != null && state.enrollment != null) {
        // The Worker decides the course. If it changed, start the new one. The
        // points are still asked below: the login list may be old.
        final moved = await repository.followWorkerCourse(learnerId);
        if (moved != null) state = moved;
      } else {
        // A new browser: build the state from the login answer.
        state = await repository.fetchState(learnerId: learnerId);
      }
      // Ask the Worker where the student is (points, unit, steps), but never
      // wait long for it. A new browser needs this most: nothing is saved there.
      if (!_lateAnswerShown.remove(learnerId)) {
        final answer = repository.refreshPoints(learnerId);
        await answer.timeout(
          ref.read(syncWaitProvider),
          onTimeout: () {
            // A slow answer is saved when it comes. Show it then, once, without
            // asking the Worker again.
            answer.whenComplete(() {
              if (!alive) return;
              _lateAnswerShown.add(learnerId);
              ref.invalidateSelf();
            });
          },
        );
      }
      return repository.restoreLocalProgress(
        await repository.readCached(learnerId) ?? state,
      );
    });

Future<LearnerStateModel> refreshLearnerState(
  WidgetRef ref,
  String learnerId,
) async {
  final repository = await ref.read(learnerStateRepositoryProvider.future);
  return repository.fetchState(learnerId: learnerId, forceRefresh: true);
}
