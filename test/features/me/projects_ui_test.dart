import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/me/my_projects.dart';
import 'package:tapapp/domain/submission/feedback_state.dart';
import 'package:tapapp/features/me/presentation/project_journey.dart';
import 'package:tapapp/features/me/presentation/project_page.dart';
import 'package:tapapp/features/me/presentation/project_sheet.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';

/// Design M-ME-01: the project path, the bottom sheet and the project page.
MyProject _p(
  String name,
  FeedbackStage stage, {
  String? feedback,
  DateTime? at,
  String? url,
}) => MyProject(
  unitName: name,
  assignmentId: 'AS-$name',
  stage: stage,
  feedback: feedback,
  createdAt: at,
  viewUrl: url,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
}

/// A full page has its own scrolling: it is shown as it is.
Future<void> _pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pump();
}

void main() {
  group('the path', () {
    final projects = [
      _p('Paper Circuit', FeedbackStage.valid),
      _p('Robot Hand', FeedbackStage.waiting),
      _p('Solar Car', FeedbackStage.notSent),
      _p('Art from Waste', FeedbackStage.notSent),
    ];

    testWidgets('title, count, hint, and each kind of node', (tester) async {
      await _pump(
        tester,
        ProjectJourney(
          projects: projects,
          studentName: 'Aarav Kumar',
          onOpen: (_) {},
          onStart: () {},
        ),
      );
      expect(find.text('My projects this year'), findsOneWidget);
      expect(find.text('1'), findsWidgets); // the counter: the number ...
      expect(find.text('/ 4 done'), findsOneWidget); // ... and the rest
      expect(
        find.text('Tap a project to see your work and feedback 👆'),
        findsOneWidget,
      );
      expect(find.text('Paper Circuit'), findsOneWidget); // done
      expect(find.text('Feedback given'), findsOneWidget);
      expect(find.text('Robot Hand'), findsOneWidget); // current
      expect(find.text('Feedback pending'), findsOneWidget);
      expect(find.text('You are here'), findsOneWidget);
      // The ones after it are locked: only "Project 3", no name.
      expect(find.text('Project 3'), findsOneWidget);
      expect(find.text('Project 4'), findsOneWidget);
      expect(find.text('Unlocks soon'), findsNWidgets(2));
      expect(find.text('Solar Car'), findsNothing);
    });

    testWidgets('tapping a done project, or the current one, opens it', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(
        tester,
        ProjectJourney(
          projects: projects,
          studentName: 'Aarav Kumar',
          onOpen: (p) => opened.add(p.unitName),
          onStart: () {},
        ),
      );
      // The map is a scroll box: bring a node into view before the tap.
      for (final name in ['Paper Circuit', 'Robot Hand']) {
        await tester.ensureVisible(find.text(name));
        await tester.pumpAndSettle();
        await tester.tap(find.text(name));
      }
      expect(opened, ['Paper Circuit', 'Robot Hand']);
    });

    testWidgets('a locked project cannot be opened', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        ProjectJourney(
          projects: projects,
          studentName: 'Aarav Kumar',
          onOpen: (p) => opened.add(p.unitName),
          onStart: () {},
        ),
      );
      await tester.tap(find.text('Project 3'));
      expect(opened, isEmpty);
    });

    testWidgets('the next project not started: "Up next" and Start Activity', (
      tester,
    ) async {
      var started = 0;
      await _pump(
        tester,
        ProjectJourney(
          projects: [
            _p('Paper Circuit', FeedbackStage.valid),
            _p('Art from Waste', FeedbackStage.notSent),
            _p('Solar Car', FeedbackStage.notSent),
          ],
          studentName: 'Aarav Kumar',
          onOpen: (_) {},
          onStart: () => started++,
        ),
      );
      expect(find.text('Up next'), findsOneWidget);
      await tester.ensureVisible(find.text('Start Activity'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start Activity'));
      expect(started, 1);
    });

    testWidgets('no projects: a friendly line, no count', (tester) async {
      await _pump(
        tester,
        ProjectJourney(
          projects: const [],
          studentName: 'Aarav Kumar',
          onOpen: (_) {},
          onStart: () {},
        ),
      );
      expect(find.textContaining('No projects yet'), findsOneWidget);
      expect(find.textContaining('done'), findsNothing);
    });
  });

  group('the project page', () {
    testWidgets(
      'feedback given: the chip, the date and what TAP Buddy thinks',
      (tester) async {
        await _pumpPage(
          tester,
          ProjectPage(
            project: _p(
              'Smart Budget',
              FeedbackStage.valid,
              feedback: 'Your budget adds up.',
              at: DateTime(2026, 9, 5, 18, 10),
            ),
            onSendAgain: () {},
          ),
        );
        expect(find.text('Smart Budget'), findsOneWidget);
        expect(find.text('Feedback given'), findsOneWidget);
        expect(find.textContaining('Shared 5 Sep'), findsOneWidget);
        expect(find.text('TAP Buddy thinks'), findsOneWidget);
        expect(find.text('Your budget adds up.'), findsOneWidget);
        expect(find.text('Send again'), findsNothing);
      },
    );

    testWidgets('waiting: TAP Buddy is still looking', (tester) async {
      await _pumpPage(
        tester,
        ProjectPage(
          project: _p('Get Ready', FeedbackStage.waiting),
          onSendAgain: () {},
        ),
      );
      expect(find.text('Feedback pending'), findsOneWidget);
      expect(
        find.text(
          "I'm still looking at your work. I'll share what I think very soon!",
        ),
        findsOneWidget,
      );
    });

    testWidgets('not valid: the warning and Send again, as often as needed', (
      tester,
    ) async {
      var again = 0;
      await _pumpPage(
        tester,
        ProjectPage(
          project: _p(
            'Art from Waste',
            FeedbackStage.notValid,
            feedback: 'This photo does not show the activity.',
          ),
          onSendAgain: () => again++,
        ),
      );
      expect(find.text('Wrong format'), findsOneWidget);
      expect(find.textContaining('do better next time'), findsOneWidget);
      await tester.tap(find.text('Send again'));
      expect(again, 1);
    });
  });

  testWidgets('the bottom sheet: the name, the state and See my work', (
    tester,
  ) async {
    var seen = 0;
    await _pump(
      tester,
      ProjectSheet(
        project: _p('Get Ready For ScratchJr', FeedbackStage.waiting),
        onSeeWork: () => seen++,
        onClose: () {},
      ),
    );
    expect(find.text('Get Ready For ScratchJr'), findsOneWidget);
    expect(find.text('Feedback pending'), findsOneWidget);
    await tester.tap(find.text('See my work'));
    expect(seen, 1);
  });

  // Tracker 18: the points of the project, in the sheet and on the page.
  group('the points of a project', () {
    Future<void> sheet(WidgetTester t, FeedbackStage st, {int review = 0}) =>
        _pump(
          t,
          ProjectSheet(
            project: _p('Get Ready', st),
            reviewPoints: review,
            onSeeWork: () {},
            onClose: () {},
          ),
        );

    testWidgets('waiting: a coin and "Points after feedback"', (tester) async {
      await sheet(tester, FeedbackStage.waiting);
      expect(find.text('Points after feedback'), findsOneWidget);
      expect(find.byKey(const ValueKey('points-coin')), findsOneWidget);
    });

    testWidgets('slow feedback says the same', (tester) async {
      await sheet(tester, FeedbackStage.slow);
      expect(find.text('Points after feedback'), findsOneWidget);
    });

    testWidgets('valid: "+N points" from the Worker rule', (tester) async {
      await sheet(tester, FeedbackStage.valid, review: 15);
      expect(find.text('+15 points'), findsOneWidget);
      expect(find.text('Points after feedback'), findsNothing);
    });

    testWidgets('valid but the rule is not known: no points line', (
      tester,
    ) async {
      await sheet(tester, FeedbackStage.valid);
      expect(find.byKey(const ValueKey('points-coin')), findsNothing);
    });

    testWidgets('not valid: +0 points', (tester) async {
      await sheet(tester, FeedbackStage.notValid, review: 15);
      expect(find.text('+0 points'), findsOneWidget);
    });

    testWidgets('not sent: no points line', (tester) async {
      await sheet(tester, FeedbackStage.notSent, review: 15);
      expect(find.byKey(const ValueKey('points-coin')), findsNothing);
    });

    testWidgets('the page shows it under the date', (tester) async {
      await _pumpPage(
        tester,
        ProjectPage(
          project: _p(
            'Get Ready',
            FeedbackStage.waiting,
            at: DateTime(2026, 9, 5, 18, 10),
          ),
          onSendAgain: () {},
        ),
      );
      expect(
        tester.getTopLeft(find.text('Points after feedback')).dy,
        greaterThan(tester.getTopLeft(find.textContaining('Shared 5 Sep')).dy),
      );
    });
  });

  // Product bug #7: on a short window the "See my work" button went below the
  // screen. The content scrolls and the button stays in view.
  testWidgets('a tall sheet scrolls and See my work stays in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    var seen = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            // As in a modal sheet: it may be as high as the window, not more.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: ProjectSheet(
                project: _p(
                  'A project with a long name that takes two lines of the sheet',
                  FeedbackStage.notValid,
                  feedback: 'This project needs another try. ' * 6,
                ),
                onSeeWork: () => seen++,
                onClose: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'the sheet overflowed');
    final button = tester.getRect(find.text('See my work'));
    expect(button.bottom, lessThanOrEqualTo(560));
    await tester.tap(find.text('See my work'));
    expect(seen, 1);
  });

  // Figma "Project Journey/mobile" (M-ME-01): Heading title, a counter with a big
  // number, Label names, Caption sub labels. Product bug #43.
  group('the Figma text styles', () {
    final projects = [
      _p('Paper Circuit', FeedbackStage.valid),
      _p('Art from Waste', FeedbackStage.notSent),
      _p('Project X', FeedbackStage.notSent),
    ];
    Future<void> pumpPath(WidgetTester tester) => _pump(
      tester,
      ProjectJourney(
        projects: projects,
        studentName: 'Aarav Kumar',
        onOpen: (_) {},
        onStart: () {},
      ),
    );
    TextStyle style(WidgetTester t, String text) =>
        t.widget<Text>(find.text(text)).style!;

    testWidgets('the title is Heading: 18 / 600', (tester) async {
      await pumpPath(tester);
      final s = style(tester, 'My projects this year');
      expect(
        [s.fontSize, s.fontWeight, s.height],
        [18, FontWeight.w600, 24 / 18],
      );
    });

    testWidgets('the counter: a Heading number and a Caption rest, in a pill', (
      tester,
    ) async {
      await pumpPath(tester);
      final counter = find.byKey(const ValueKey('projects-counter'));
      expect(tester.getSize(counter).height, 36);
      final box =
          tester.widget<Container>(counter).decoration! as BoxDecoration;
      expect(box.color, const Color(0xFFE8E8FB));
      final number = tester
          .widget<Text>(find.descendant(of: counter, matching: find.text('1')))
          .style!;
      expect([number.fontSize, number.fontWeight], [18, FontWeight.w600]);
      expect(number.color, const Color(0xFF3E3EA8));
      final rest = style(tester, '/ 3 done');
      expect([rest.fontSize, rest.fontWeight], [12, FontWeight.w400]);
      expect(rest.color, const Color(0xFF3E3EA8));
    });

    testWidgets('names are Label 14 / 500, grey when locked', (tester) async {
      await pumpPath(tester);
      final current = style(tester, 'Art from Waste');
      expect([current.fontSize, current.fontWeight], [14, FontWeight.w500]);
      expect(current.color, const Color(0xFF1C1C21));
      final locked = style(tester, 'Project 3');
      expect([locked.fontSize, locked.fontWeight], [14, FontWeight.w500]);
      expect(locked.color, const Color(0xFF6E6E7A));
    });

    testWidgets('sub labels are Caption 12; "Up next" is accent', (
      tester,
    ) async {
      await pumpPath(tester);
      final next = style(tester, 'Up next');
      expect([next.fontSize, next.fontWeight], [12, FontWeight.w400]);
      expect(next.color, const Color(0xFF3E3EA8));
      final soon = style(tester, 'Unlocks soon');
      expect([soon.fontSize, soon.fontWeight], [12, FontWeight.w400]);
      expect(soon.color, const Color(0xFF6E6E7A));
    });

    testWidgets(
      '"You are here" is Caption 12 and "Start Activity" is Label 14',
      (tester) async {
        await pumpPath(tester);
        final tag = style(tester, 'You are here');
        expect([tag.fontSize, tag.fontWeight], [12, FontWeight.w400]);
        final start = style(tester, 'Start Activity');
        expect([start.fontSize, start.fontWeight], [14, FontWeight.w500]);
        expect(start.color, const Color(0xFF3E3EA8));
      },
    );
  });

  // Figma "Journey map" (M-ME-01): a grey 400 high box that scrolls, the path
  // goes up with the finish trophy at the top, circles 80 (the current one 96
  // with a 124 ring), a zigzag, no connector lines, a flag at the start.
  group('the Figma journey map', () {
    final projects = [
      _p('Done One', FeedbackStage.valid),
      _p('Done Two', FeedbackStage.valid),
      _p('Art from Waste', FeedbackStage.notSent),
      _p('Three', FeedbackStage.notSent),
      _p('Four', FeedbackStage.notSent),
      _p('Five', FeedbackStage.notSent),
    ];
    Future<void> pumpMap(WidgetTester tester) async {
      await _pump(
        tester,
        ProjectJourney(
          projects: projects,
          studentName: 'Aarav Kumar',
          onOpen: (_) {},
          onStart: () {},
          subject: 'coding',
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder circle(String state) => find.byKey(ValueKey('node-circle-$state'));

    testWidgets('a grey box, 400 high, radius 16, that clips and scrolls', (
      tester,
    ) async {
      await pumpMap(tester);
      final map = find.byKey(const ValueKey('journey-map'));
      expect(tester.getSize(map).height, 400);
      final box = tester.widget<Container>(map);
      final d = box.decoration! as BoxDecoration;
      expect(d.color, const Color(0xFFF7F7F8));
      expect(d.borderRadius, BorderRadius.circular(16));
      expect(box.clipBehavior, Clip.antiAlias);
      expect(
        find.descendant(of: map, matching: find.byType(SingleChildScrollView)),
        findsOneWidget,
      );
    });

    testWidgets('circles: 80 for locked and done, 96 for the current', (
      tester,
    ) async {
      await pumpMap(tester);
      expect(tester.getSize(circle('locked').first), const Size(80, 80));
      expect(tester.getSize(circle('done').first), const Size(80, 80));
      expect(tester.getSize(circle('current')), const Size(96, 96));
      expect(
        tester.getSize(find.byKey(const ValueKey('node-ring'))),
        const Size(124, 124),
      );
    });

    testWidgets('colours and icons follow the Figma', (tester) async {
      await pumpMap(tester);
      Color fill(Finder f) =>
          (tester.widget<Container>(f).decoration! as BoxDecoration).color!;
      expect(fill(circle('locked').first), const Color(0xFFEEEEF1));
      expect(fill(circle('done').first), const Color(0xFF5B5BD6));
      expect(fill(circle('current')), const Color(0xFF5B5BD6));
      expect(
        fill(find.byKey(const ValueKey('node-ring'))),
        const Color(0xFFE8E8FB),
      );
      AppIcon icon(Finder c) => tester.widget<AppIcon>(
        find.descendant(of: c, matching: find.byType(AppIcon)),
      );
      expect(icon(circle('locked').first).asset, AppIcons.lock);
      expect(icon(circle('locked').first).size, 30);
      expect(icon(circle('done').first).asset, AppIcons.coding); // subject
      expect(icon(circle('current')).size, 36);
    });

    testWidgets('the path goes up: locked above the current, done below', (
      tester,
    ) async {
      await pumpMap(tester);
      final locked = tester.getTopLeft(circle('locked').first).dy;
      final current = tester.getTopLeft(circle('current')).dy;
      final done = tester.getTopLeft(circle('done').first).dy;
      expect(locked, lessThan(current));
      expect(current, lessThan(done));
    });

    testWidgets(
      'a zigzag: the nodes are not in one column, and there are no connector lines',
      (tester) async {
        await pumpMap(tester);
        final xs = {
          for (final c in [
            ...circle('locked').evaluate(),
            ...circle('done').evaluate(),
            ...circle('current').evaluate(),
          ])
            tester.getCenter(find.byWidget(c.widget)).dx.round(),
        };
        expect(xs.length, greaterThanOrEqualTo(3));
        expect(find.byKey(const ValueKey('journey-connector')), findsNothing);
      },
    );

    testWidgets(
      'the finish trophy is at the top, the start flag at the bottom',
      (tester) async {
        await pumpMap(tester);
        final finish = find.byKey(const ValueKey('journey-finish'));
        expect(tester.getSize(finish), const Size(64, 64));
        expect(
          (tester.widget<Container>(finish).decoration! as BoxDecoration).color,
          Colors.white,
        );
        expect(
          tester
              .widget<AppIcon>(
                find.descendant(of: finish, matching: find.byType(AppIcon)),
              )
              .asset,
          AppIcons.trophy,
        );
        final top = tester.getTopLeft(finish).dy;
        final first = tester.getTopLeft(circle('locked').first).dy;
        expect(top, lessThan(first));
        final flag = find.textContaining('🚩');
        expect(flag, findsOneWidget);
        expect(
          tester.getTopLeft(flag).dy,
          greaterThan(tester.getTopLeft(circle('done').last).dy),
        );
      },
    );

    testWidgets('the map starts scrolled so the current project is in view', (
      tester,
    ) async {
      await pumpMap(tester);
      final box = tester.getRect(find.byKey(const ValueKey('journey-map')));
      final current = tester.getRect(circle('current'));
      expect(current.top, greaterThanOrEqualTo(box.top));
      expect(current.bottom, lessThanOrEqualTo(box.bottom));
    });
  });
}
