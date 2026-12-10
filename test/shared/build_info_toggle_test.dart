import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/core/constants/build_info.dart';
import 'package:tapapp/features/auth/presentation/open_link_screen.dart';
import 'package:tapapp/features/me/presentation/me_view.dart';
import 'package:tapapp/shared/widgets/app_header.dart' show PostOnboardingBrand;
import 'package:tapapp/shared/widgets/build_info_toggle.dart';

/// Before a deploy, the tester must read which commit, which Flutter and which
/// Worker a build uses. Long-press the logo, or tap it 5 times (a long press does
/// not always work in the WhatsApp browser). The line opens in a dialog.
void main() {
  Future<void> pumpBrand(WidgetTester tester, {bool selectable = false}) async {
    const brand = Center(child: BuildInfoToggle(child: Text('TAP')));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: selectable ? const SelectionArea(child: brand) : brand,
        ),
      ),
    );
  }

  testWidgets('a long press opens the build line in a dialog', (tester) async {
    await pumpBrand(tester);
    expect(find.textContaining('Build '), findsNothing);

    await tester.longPress(find.text('TAP'));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
    expect(find.textContaining('API '), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Build '), findsNothing);
  });

  testWidgets('5 quick taps open it too (WhatsApp has no long press)', (
    tester,
  ) async {
    await pumpBrand(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('TAP'));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Build '), findsNothing); // 4 are not enough
    await tester.tap(find.text('TAP'));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  testWidgets('slow taps do not count', (tester) async {
    await pumpBrand(tester);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('TAP'));
      await tester.pump(const Duration(seconds: 2));
    }
    expect(find.textContaining('Build '), findsNothing);
  });

  // Every screen is inside a SelectionArea (text can be copied). A long press
  // on text starts a selection there, so the logo must keep its own long press.
  testWidgets('it still works inside a SelectionArea', (tester) async {
    await pumpBrand(tester, selectable: true);
    await tester.longPress(find.text('TAP'));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  // In the browser, quick taps inside a SelectionArea select words (a double
  // tap) and can win over the logo's own tap. The logo reads raw pointer events.
  testWidgets('5 quick taps work inside a SelectionArea too', (tester) async {
    await pumpBrand(tester, selectable: true);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('TAP'));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  testWidgets('a held press (no move) opens it', (tester) async {
    await pumpBrand(tester, selectable: true);
    final g = await tester.startGesture(tester.getCenter(find.text('TAP')));
    await tester.pump(const Duration(milliseconds: 900));
    await g.up();
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  testWidgets('the logos in every header have it (Home, Gallery, Me)', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PostOnboardingBrand())),
    );
    await tester.longPress(find.byType(PostOnboardingBrand));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  testWidgets('the open-link page has it (a student with no sign-in)', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OpenLinkScreen()));
    await tester.pump();
    await tester.longPress(find.byIcon(Icons.chat_bubble_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  testWidgets('the Me page has it (a signed-in student)', (tester) async {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MeView(
            studentName: 'Asha',
            grade: '5',
            school: null,
            points: 1,
            level: null,
            projects: const [],
            onSwitchProfile: () {},
            onSettings: () {},
            onEditProfile: () {},
            onOpenProject: (_) {},
            onStartActivity: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    // The logos at the top of Me (the grey "TAP" mark is gone, product bug #40).
    await tester.longPress(find.byType(PostOnboardingBrand));
    await tester.pumpAndSettle();
    expect(find.text(BuildInfo.label), findsOneWidget);
  });

  test('the build line is used by a screen, not only defined', () {
    final users = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('build_info.dart')) continue;
      if (f.readAsStringSync().contains('BuildInfo')) users.add(f.path);
    }
    expect(users, isNotEmpty);
  });
}
