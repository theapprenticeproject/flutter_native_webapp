import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tapapp/core/router/app_routes.dart';
import 'package:tapapp/domain/profile/active_profile_model.dart';
import 'package:tapapp/domain/profile/profile_provider.dart';
import 'package:tapapp/features/welcome/presentation/welcome_screen.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// R-3: after the student is chosen there is a "Welcome back" screen. The
/// Continue button works at once: a tester waited 5 seconds for nothing.
Future<void> _pumpFor(
  WidgetTester tester,
  String? name, {
  String? grade,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeBackScreen(),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('HOME')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activeProfileProvider.overrideWith(
          (ref) async => ActiveProfileModel(
            phone: '',
            learnerId: 'S1',
            studentName: name,
            grade: grade,
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Continue works at once and goes Home', (tester) async {
    var done = 0;
    final router = GoRouter(
      initialLocation: AppRoutes.welcome,
      routes: [
        GoRoute(
          path: AppRoutes.welcome,
          builder: (_, _) => WelcomeBackScreen(onDone: () => done++),
        ),
        GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('HOME')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeProfileProvider.overrideWith(
            (ref) async => const ActiveProfileModel(
              phone: '',
              learnerId: 'S1',
              studentName: 'Asha',
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(); // no waiting: the screen is just shown

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNotNull, reason: 'enabled without a wait');

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(done, 1);
    expect(find.text('HOME'), findsOneWidget);
  });

  // Product team (copy sheet TXT-0113, 10 Dec): the heading says the class the
  // student is in now. The class comes with the login (`grade`).
  group('the welcome heading follows the design', () {
    testWidgets('one heading with both lines, the first name only', (
      tester,
    ) async {
      await _pumpFor(tester, 'Aarav Kumar', grade: '6');
      expect(
        find.text(
          "Welcome back, Aarav!\nYou're now in Class 6! Let's see what's new.",
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Kumar'), findsNothing);
    });

    testWidgets('the class is not known: no class line', (tester) async {
      for (final none in [null, '', '  ']) {
        await _pumpFor(tester, 'Aarav', grade: none);
        expect(
          find.text("Welcome back, Aarav!\nLet's see what's new."),
          findsOneWidget,
          reason: 'grade: "$none"',
        );
        expect(find.textContaining('Class'), findsNothing);
      }
    });

    testWidgets('the heading is bold, dark and 24', (tester) async {
      await _pumpFor(tester, 'Aarav Kumar', grade: '6');
      final style = tester
          .widget<Text>(find.textContaining('Welcome back'))
          .style;
      expect(style?.fontSize, 24);
      expect(style?.fontWeight, FontWeight.w700);
      expect(style?.color, const Color(0xFF1C1C21));
    });

    testWidgets('the old question is gone', (tester) async {
      await _pumpFor(tester, 'Aarav Kumar', grade: '6');
      expect(find.textContaining('Are you ready for a New Year'), findsNothing);
    });

    testWidgets('a name with a trailing space has no space before "!"', (
      tester,
    ) async {
      await _pumpFor(tester, 'Supriya ', grade: '6');
      expect(find.textContaining('Supriya!'), findsOneWidget);
      expect(find.textContaining('Supriya !'), findsNothing);
    });

    testWidgets('no name: "there"', (tester) async {
      await _pumpFor(tester, null, grade: '6');
      expect(find.textContaining('Welcome back, there!'), findsOneWidget);
    });

    test('the Hindi text, with and without the class', () {
      final hi = lookupAppLocalizations(const Locale('hi'));
      expect(
        hi.welcomeHeading('Aarav', '6'),
        'Aarav, तुम्हें फिर से देखकर अच्छा लगा!\n'
        'अब तुम क्लास 6 में हो! चलो, देखते हैं क्या नया है।',
      );
      expect(
        hi.welcomeHeadingNoClass('Aarav'),
        'Aarav, तुम्हें फिर से देखकर अच्छा लगा!\nचलो, देखते हैं क्या नया है।',
      );
    });
  });
}
