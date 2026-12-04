import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/app_header.dart';

/// The Home design shows the points as "3 Points" (with the word). The activity
/// header shows only the number next to the coin ("40").
Future<void> _pump(WidgetTester tester, Widget header) async {
  tester.view.physicalSize = const Size(600, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: header)));
  await tester.pump();
}

void main() {
  askTapButtonTests();
  testWidgets('Home header: "3 Points"', (tester) async {
    await _pump(
      tester,
      const AppHeader(
        title: 'Home',
        studentName: 'Aarav',
        points: 3,
        showStudentSummary: true,
      ),
    );
    expect(find.text('3 Points'), findsOneWidget);
  });

  testWidgets('one point is "1 Point"', (tester) async {
    await _pump(
      tester,
      const AppHeader(
        title: 'Home',
        studentName: 'Aarav',
        points: 1,
        showStudentSummary: true,
      ),
    );
    expect(find.text('1 Point'), findsOneWidget);
  });

  testWidgets('no points yet: "0 Points"', (tester) async {
    await _pump(
      tester,
      const AppHeader(
        title: 'Home',
        studentName: 'Aarav',
        points: 0,
        showStudentSummary: true,
      ),
    );
    expect(find.text('0 Points'), findsOneWidget);
  });

  testWidgets('the activity header shows only the number', (tester) async {
    await _pump(
      tester,
      const AppHeader(
        title: 'Intro',
        points: 40,
        showBack: true,
        showPoints: true,
      ),
    );
    expect(find.text('40'), findsOneWidget);
    expect(find.textContaining('Points'), findsNothing);
  });

  // The Home design (M-F2-01): "Hi Aarav 👋" and the points pill on one row, no
  // line "Ready for today's class?" under it, and a ring-shaped coin.
  group('the Home header follows the design', () {
    const home = AppHeader(
      title: 'Home',
      studentName: 'Aarav',
      points: 3,
      showStudentSummary: true,
    );

    testWidgets('no "Ready for today\'s class?" line', (tester) async {
      await _pump(tester, home);
      expect(find.text("Ready for today's class?"), findsNothing);
    });

    testWidgets('a subtitle that is given is still shown (Me)', (tester) async {
      await _pump(
        tester,
        const AppHeader(
          title: 'Me',
          studentName: 'Aarav',
          points: 3,
          showStudentSummary: true,
          subtitle: 'Have a look at your progress',
        ),
      );
      expect(find.text('Have a look at your progress'), findsOneWidget);
    });

    testWidgets('the greeting is above the pill (tracker 14)', (tester) async {
      await _pump(tester, home);
      final hi = tester.getCenter(find.textContaining('Hi Aarav'));
      final pill = tester.getCenter(find.text('3 Points'));
      expect(pill.dy, greaterThan(hi.dy + 20));
    });

    testWidgets('the pill is 40 high with the ring coin', (tester) async {
      await _pump(tester, home);
      final pill = find.ancestor(
        of: find.text('3 Points'),
        matching: find.byKey(const ValueKey('points-pill')),
      );
      expect(tester.getSize(pill).height, 40);
      expect(find.byKey(const ValueKey('points-coin')), findsOneWidget);
    });

    testWidgets('a divider between the two logos', (tester) async {
      await _pump(tester, home);
      expect(find.byKey(const ValueKey('logo-divider')), findsOneWidget);
    });
  });
}

/// Design M-F2-01 and M-C01: the header has an "Ask TAP" button.
void askTapButtonTests() {
  group('the Ask TAP button', () {
    testWidgets('Home header: shown, and it works', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        AppHeader(
          title: 'Home',
          studentName: 'Aarav',
          points: 3,
          showStudentSummary: true,
          onAskTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Ask TAP'));
      expect(taps, 1);
    });

    testWidgets('activity header: shown, and it works', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        AppHeader(
          title: 'Unit',
          showBack: true,
          showPoints: true,
          points: 40,
          onAskTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Ask TAP'));
      expect(taps, 1);
    });

    testWidgets('no callback, no button', (tester) async {
      await _pump(
        tester,
        const AppHeader(
          title: 'Home',
          studentName: 'A',
          showStudentSummary: true,
        ),
      );
      expect(find.text('Ask TAP'), findsNothing);
    });
  });

  // Figma M-C01 and M-C03: the activity header is 69 high. The start screen has
  // the activity name and Ask TAP, and no points. The later screens have the
  // points and Ask TAP, and no name.
  group('the activity header follows the design', () {
    testWidgets('start screen: the name and Ask TAP, no points pill', (
      tester,
    ) async {
      await _pump(
        tester,
        AppHeader(
          title: 'Get Ready For ScratchJr',
          showBack: true,
          points: 40,
          onAskTap: () {},
        ),
      );
      expect(find.text('Get Ready For ScratchJr'), findsOneWidget);
      expect(find.text('Ask TAP'), findsOneWidget);
      expect(find.byKey(const ValueKey('points-pill')), findsNothing);
      expect(tester.getSize(find.byType(AppHeader)).height, 69);
    });

    testWidgets('later screens: the points and Ask TAP, no name', (
      tester,
    ) async {
      await _pump(
        tester,
        AppHeader(
          title: '',
          showBack: true,
          showPoints: true,
          points: 40,
          onAskTap: () {},
        ),
      );
      expect(find.byKey(const ValueKey('points-pill')), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('Ask TAP'), findsOneWidget);
      expect(tester.getSize(find.byType(AppHeader)).height, 69);
    });

    testWidgets('Ask TAP is 96 wide and 48 high, as in Figma', (tester) async {
      await _pump(
        tester,
        AppHeader(title: 'Unit', showBack: true, points: 1, onAskTap: () {}),
      );
      final size = tester.getSize(find.byType(AskTapButton));
      expect(size.height, 48);
      expect(size.width, closeTo(96, 8));
    });
  });

  // Design: two coins. The ring with a diamond is the TOTAL points (Home, Me). The
  // brown and orange coin with a star is the points of THIS ACTIVITY (the activity
  // screens and the Home card).
  group('two coins', () {
    testWidgets('Home: the total points have the ring coin', (tester) async {
      await _pump(
        tester,
        const AppHeader(
          title: 'Home',
          studentName: 'Aarav',
          points: 3,
          showStudentSummary: true,
        ),
      );
      expect(find.byKey(const ValueKey('points-coin')), findsOneWidget);
      expect(find.byKey(const ValueKey('activity-points-coin')), findsNothing);
    });

    testWidgets('the activity header: the points of the activity', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppHeader(
          title: '',
          showBack: true,
          showPoints: true,
          pointsAreActivity: true,
          points: 40,
        ),
      );
      expect(
        find.byKey(const ValueKey('activity-points-coin')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('points-coin')), findsNothing);
      expect(find.text('40'), findsOneWidget);
    });
  });

  // Tracker 17 (Figma M-C03): no line between the back-button bar and the step
  // bar. The step bar draws its own line below. With no step bar (the start
  // page) the header keeps its line.
  Border? bottomOf(WidgetTester tester) {
    final box = tester.widget<Container>(find.byType(Container).first);
    return (box.decoration! as BoxDecoration).border as Border?;
  }

  testWidgets('the back header has no line when a step bar follows', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppHeader(title: '', showBack: true, showDivider: false),
        ),
      ),
    );
    expect(bottomOf(tester), isNull);
  });

  testWidgets('the back header has a #DEDEE3 line by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppHeader(title: '', showBack: true)),
      ),
    );
    expect(bottomOf(tester)!.bottom.color, const Color(0xFFDEDEE3));
  });
}
