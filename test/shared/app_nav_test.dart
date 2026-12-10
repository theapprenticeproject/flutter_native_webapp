import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tapapp/core/router/app_routes.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';
import 'package:tapapp/shared/widgets/app_nav.dart';

/// R-1: the bottom bar has 3 items: Home, Gallery, Me. There is no Class tab
/// (R-2: the activity opens from Home, it is not a tab).
Future<GoRouter> _pump(WidgetTester tester, {String start = '/home'}) async {
  Widget page(String name) => AppNav(child: Center(child: Text('$name PAGE')));
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: AppRoutes.home, builder: (_, _) => page('Home')),
      GoRoute(path: AppRoutes.gallery, builder: (_, _) => page('Gallery')),
      GoRoute(path: AppRoutes.me, builder: (_, _) => page('Me')),
      GoRoute(path: AppRoutes.classroom, builder: (_, _) => page('Class')),
      GoRoute(path: AppRoutes.profile, builder: (_, _) => page('Settings')),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the bar has exactly Home, Gallery and Me', (tester) async {
    await _pump(tester);
    for (final label in ['Home', 'Gallery', 'Profile']) {
      expect(
        find.widgetWithText(InkWell, label),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.widgetWithText(InkWell, 'Class'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Passport'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Account'), findsNothing);
    expect(find.byType(InkWell), findsNWidgets(3));
  });

  testWidgets('Gallery and Me open their pages', (tester) async {
    await _pump(tester);

    await tester.tap(find.widgetWithText(InkWell, 'Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Gallery PAGE'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Me PAGE'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'Home'));
    await tester.pumpAndSettle();
    expect(find.text('Home PAGE'), findsOneWidget);
  });

  testWidgets('the activity (opened from Home) keeps Home as the active tab', (
    tester,
  ) async {
    await _pump(tester, start: AppRoutes.classroom);
    // The active tab is drawn as a filled button with white text.
    final home = tester.widget<Text>(find.text('Home'));
    final gallery = tester.widget<Text>(find.text('Gallery'));
    expect(home.style?.color, Colors.white);
    expect(gallery.style?.color, isNot(Colors.white));
  });

  testWidgets('Me stays the active tab on the Settings page', (tester) async {
    await _pump(tester, start: AppRoutes.profile);
    final me = tester.widget<Text>(find.text('Profile'));
    expect(me.style?.color, Colors.white);
  });

  testWidgets('on Settings, tapping the highlighted Me tab goes back to Me', (
    tester,
  ) async {
    await _pump(tester, start: AppRoutes.profile);
    expect(find.text('Settings PAGE'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Me PAGE'), findsOneWidget);
  });

  testWidgets('tapping the tab you are on does nothing', (tester) async {
    final router = await _pump(tester, start: AppRoutes.home);
    await tester.tap(find.widgetWithText(InkWell, 'Home'));
    await tester.pumpAndSettle();
    expect(find.text('Home PAGE'), findsOneWidget);
    expect(router.state.matchedLocation, AppRoutes.home);
  });

  group('the icons are the Figma icons', () {
    String icon(WidgetTester tester, String label) => tester
        .widget<AppIcon>(
          find.descendant(
            of: find.widgetWithText(InkWell, label),
            matching: find.byType(AppIcon),
          ),
        )
        .asset;

    testWidgets('outline when not selected, solid when selected', (
      tester,
    ) async {
      await _pump(tester);
      expect(icon(tester, 'Home'), AppIcons.homeSolid);
      expect(icon(tester, 'Gallery'), AppIcons.skillPassport);
      expect(icon(tester, 'Profile'), AppIcons.profile);

      await tester.tap(find.widgetWithText(InkWell, 'Gallery'));
      await tester.pumpAndSettle();
      expect(icon(tester, 'Gallery'), AppIcons.skillPassportSolid);
      expect(icon(tester, 'Home'), AppIcons.home);
    });

    test('the nav and the header use no Material icons', () {
      for (final file in [
        'lib/shared/widgets/app_nav.dart',
        'lib/shared/widgets/app_header.dart',
      ]) {
        expect(
          RegExp(
            r'(?<![A-Za-z])Icons\.',
          ).hasMatch(File(file).readAsStringSync()),
          isFalse,
          reason: '$file: use AppIcon with the Figma icons',
        );
      }
    });
  });
}
