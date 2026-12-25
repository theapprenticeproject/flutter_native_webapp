import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tapapp/core/network/api_exception.dart';
import 'package:tapapp/domain/auth/auth_provider.dart';
import 'package:tapapp/domain/auth/magic_link_repository.dart';
import 'package:tapapp/domain/auth/redeemed_student.dart';
import 'package:tapapp/domain/learning_progress/activity_models.dart';
import 'package:tapapp/domain/learning_progress/classroom_progress_stage.dart';
import 'package:tapapp/domain/learning_progress/home_dashboard_provider.dart';
import 'package:tapapp/domain/submission/feedback_state.dart';
import 'package:tapapp/features/auth/presentation/link_sign_in_screen.dart';

class _FakeRepo implements MagicLinkRepository {
  _FakeRepo(this.onRedeem);
  final Future<RedeemResult> Function(String code) onRedeem;
  final codes = <String>[];
  final studentIds = <String?>[];

  @override
  Future<RedeemResult> redeem(String code, {String? studentId}) {
    codes.add(code);
    studentIds.add(studentId);
    return onRedeem(code);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RedeemedStudent _s(String id) =>
    RedeemedStudent(studentId: id, name: id, grade: '5');

Future<void> _pump(
  WidgetTester tester,
  _FakeRepo repo, {
  String location = '/l/CODE-1',
  LearningStage? stage, // null: the dashboard fails
}) async {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/l/:code',
        builder: (_, state) => LinkSignInScreen(
          code: state.pathParameters['code']!,
          studentId: state.uri.queryParameters['st_id'],
        ),
      ),
      GoRoute(
        path: '/classroom',
        builder: (_, _) => const Text('CLASSROOM PAGE'),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Text('HOME PAGE')),
      GoRoute(
        path: '/profile-select',
        builder: (_, _) => const Text('PICKER PAGE'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        magicLinkRepositoryProvider.overrideWith((ref) async => repo),
        learningDashboardProvider.overrideWith((ref) async {
          if (stage == null) throw StateError('offline');
          final atFeedback = stage == LearningStage.feedbackReady;
          return LearningDashboard(
            progress: LearningProgress(
              studentName: 'Asha',
              points: 0,
              videoDone: true,
              submissionDone: atFeedback,
              quizDone: atFeedback,
              classroomStage: atFeedback
                  ? ClassroomProgressStage.resultsReady
                  : stage == LearningStage.submissionPending
                  ? ClassroomProgressStage.awaitingFeedback
                  : ClassroomProgressStage.submitProject,
            ),
            unit: null,
            hasEnrollment: true,
            feedback: atFeedback ? FeedbackStage.valid : null,
          );
        }),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one student goes straight to Home', (tester) async {
    final a = _s('S1');
    final repo = _FakeRepo(
      (_) async => RedeemResult(students: [a], activeStudent: a),
    );
    await _pump(tester, repo);
    expect(repo.codes, ['CODE-1']);
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  testWidgets('several students go to the name picker', (tester) async {
    final a = _s('S1');
    final repo = _FakeRepo(
      (_) async => RedeemResult(students: [a, _s('S2')], activeStudent: a),
    );
    await _pump(tester, repo);
    expect(find.text('PICKER PAGE'), findsOneWidget);
  });

  testWidgets('an expired link shows a plain message, no code or exception', (
    tester,
  ) async {
    final repo = _FakeRepo(
      (_) async => throw ApiException('UNAUTHORIZED', 'magic link has expired'),
    );
    await _pump(tester, repo);
    expect(find.textContaining('link'), findsWidgets);
    expect(find.textContaining('UNAUTHORIZED'), findsNothing);
    expect(find.textContaining('expired'), findsNothing);
    expect(find.text('HOME PAGE'), findsNothing);
  });

  testWidgets('a phone with no student shows a plain message', (tester) async {
    final repo = _FakeRepo(
      (_) async => throw ApiException('STUDENT_NOT_FOUND', 'no student'),
    );
    await _pump(tester, repo);
    expect(find.textContaining('STUDENT_NOT_FOUND'), findsNothing);
    expect(find.textContaining('not signed up'), findsOneWidget);
  });

  testWidgets('a network failure offers Try again, and it tries again', (
    tester,
  ) async {
    var calls = 0;
    final a = _s('S1');
    final repo = _FakeRepo((_) async {
      calls++;
      if (calls == 1) throw StateError('offline');
      return RedeemResult(students: [a], activeStudent: a);
    });
    await _pump(tester, repo);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('HOME PAGE'), findsOneWidget);
  });

  // Feedback-ready message (11 Dec): ?st_id=<id> names the child. If that child's
  // activity is at the feedback stage the student lands in the classroom, where
  // the Results chat (or the wrong-submission chat) is. Otherwise on Home.
  group('a link with st_id', () {
    RedeemResult chosen(RedeemedStudent s, List<RedeemedStudent> all) =>
        RedeemResult(students: all, activeStudent: s, chosen: true);

    testWidgets('the child is at the feedback stage: the classroom', (
      tester,
    ) async {
      final a = _s('S1');
      final b = _s('S2');
      final repo = _FakeRepo((_) async => chosen(b, [a, b]));
      await _pump(
        tester,
        repo,
        location: '/l/CODE-1?st_id=S2',
        stage: LearningStage.feedbackReady,
      );
      expect(repo.studentIds, ['S2']);
      expect(find.text('CLASSROOM PAGE'), findsOneWidget);
      expect(find.text('PICKER PAGE'), findsNothing);
    });

    // If st_id were sent on every link by mistake, it must not skip the picker
    // for a child who has no feedback waiting.
    testWidgets('another stage, several children: the picker, as before', (
      tester,
    ) async {
      final a = _s('S1');
      final b = _s('S2');
      final repo = _FakeRepo((_) async => chosen(b, [a, b]));
      await _pump(
        tester,
        repo,
        location: '/l/CODE-1?st_id=S2',
        stage: LearningStage.sendProject,
      );
      expect(find.text('PICKER PAGE'), findsOneWidget);
      expect(find.text('CLASSROOM PAGE'), findsNothing);
    });

    testWidgets('another stage, one child: Home', (tester) async {
      final a = _s('S1');
      final repo = _FakeRepo((_) async => chosen(a, [a]));
      await _pump(
        tester,
        repo,
        location: '/l/CODE-1?st_id=S1',
        stage: LearningStage.sendProject,
      );
      expect(find.text('HOME PAGE'), findsOneWidget);
    });

    testWidgets('feedback still pending: not the classroom', (tester) async {
      final a = _s('S1');
      final b = _s('S2');
      final repo = _FakeRepo((_) async => chosen(b, [a, b]));
      await _pump(
        tester,
        repo,
        location: '/l/CODE-1?st_id=S2',
        stage: LearningStage.submissionPending,
      );
      expect(find.text('CLASSROOM PAGE'), findsNothing);
      expect(find.text('PICKER PAGE'), findsOneWidget);
    });

    testWidgets('the stage cannot be read, one child: Home, no error', (
      tester,
    ) async {
      final a = _s('S1');
      final repo = _FakeRepo((_) async => chosen(a, [a]));
      await _pump(tester, repo, location: '/l/CODE-1?st_id=S1');
      expect(find.text('HOME PAGE'), findsOneWidget);
    });

    testWidgets('the child is not on the phone: the picker, as before', (
      tester,
    ) async {
      final a = _s('S1');
      final repo = _FakeRepo(
        (_) async => RedeemResult(students: [a, _s('S2')], activeStudent: a),
      );
      await _pump(
        tester,
        repo,
        location: '/l/CODE-1?st_id=NOPE',
        stage: LearningStage.feedbackReady,
      );
      expect(find.text('PICKER PAGE'), findsOneWidget);
    });

    testWidgets('no st_id: nothing changes, even at the feedback stage', (
      tester,
    ) async {
      final a = _s('S1');
      final repo = _FakeRepo(
        (_) async => RedeemResult(students: [a], activeStudent: a),
      );
      await _pump(tester, repo, stage: LearningStage.feedbackReady);
      expect(repo.studentIds, [null]);
      expect(find.text('HOME PAGE'), findsOneWidget);
    });
  });
}
