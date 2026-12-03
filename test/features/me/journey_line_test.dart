import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/me/my_projects.dart';
import 'package:tapapp/domain/submission/feedback_state.dart';
import 'package:tapapp/features/me/presentation/project_journey.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// The line under "My projects this year" (Figma M-ME-01 and M-ME-02). The
/// number of projects left comes from the journey itself: the circles.
List<MyProject> _projects(int done, int total) => [
  for (var i = 0; i < total; i++)
    MyProject(
      unitName: 'P$i',
      assignmentId: 'AS$i',
      stage: i < done ? FeedbackStage.valid : FeedbackStage.notSent,
    ),
];

Future<void> _pump(WidgetTester tester, int done, int total) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectJourney(
            projects: _projects(done, total),
            studentName: 'Aarav',
            onOpen: (_) {},
            onStart: () {},
            now: DateTime(2026, 12, 3),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test('the school year runs April to March', () {
    expect(schoolYearLabel(DateTime(2026, 12, 3)), '2026–27');
    expect(schoolYearLabel(DateTime(2027, 2, 1)), '2026–27');
    expect(schoolYearLabel(DateTime(2027, 4, 1)), '2027–28');
    expect(schoolYearLabel(DateTime(2099, 12, 1)), '2099–00');
  });

  testWidgets('half done: "Halfway there!" with the projects left', (
    tester,
  ) async {
    await _pump(tester, 3, 6);
    expect(
      find.text('Halfway there! Finish 3 more to complete 2026–27 🎉'),
      findsOneWidget,
    );
  });

  testWidgets('more than half: the number left follows the circles', (
    tester,
  ) async {
    await _pump(tester, 4, 6);
    expect(find.textContaining('Finish 2 more'), findsOneWidget);
  });

  testWidgets('a new student: "Your journey starts here!"', (tester) async {
    await _pump(tester, 0, 6);
    expect(find.textContaining('Your journey starts here!'), findsOneWidget);
    expect(find.textContaining('Halfway'), findsNothing);
  });

  testWidgets('less than half, or all done: neither line', (tester) async {
    await _pump(tester, 1, 6);
    expect(find.textContaining('Halfway'), findsNothing);
    expect(find.textContaining('journey starts'), findsNothing);
    await _pump(tester, 6, 6);
    expect(find.textContaining('Halfway'), findsNothing);
  });

  testWidgets('the line is Caption 12 grey, above the hint', (tester) async {
    await _pump(tester, 3, 6);
    final line = find.textContaining('Halfway there!');
    final s = tester.widget<Text>(line).style!;
    expect([s.fontSize, s.fontWeight], [12, FontWeight.w400]);
    expect(s.color, const Color(0xFF6E6E7A));
    expect(
      tester.getTopLeft(line).dy,
      lessThan(tester.getTopLeft(find.textContaining('Tap a project')).dy),
    );
  });
}
