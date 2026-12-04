import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/settings/presentation/edit_profile_screen.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// Figma M-ME-03: Edit profile. There is no profile API yet, so "Update &
/// continue" saves nothing: it goes back.
Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onBack,
  String language = 'Hindi',
  String phone = '',
}) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: EditProfileForm(
        firstName: TextEditingController(text: 'Aarav'),
        lastName: TextEditingController(text: 'Kumar'),
        language: language,
        phone: phone,
        onBack: onBack ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('shows the Figma form', (tester) async {
    await _pump(tester);
    for (final t in [
      'Edit profile',
      'Update your details',
      'Personal Details',
      'First name',
      'Last name',
      'Language',
      'Hindi',
      'Is a brother or sister also using TAP?',
      'Phone number',
      'Verified ✓',
      'Update & continue',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('AK'), findsOneWidget); // initials, never a photo (R-60)
    expect(find.widgetWithText(TextField, 'Aarav'), findsOneWidget);
  });

  testWidgets('the title is Title 24/700 and the button is 56 high', (
    tester,
  ) async {
    await _pump(tester);
    final s = tester.widget<Text>(find.text('Edit profile')).style!;
    expect([s.fontSize, s.fontWeight], [24, FontWeight.w700]);
    await tester.ensureVisible(find.text('Update & continue'));
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('Update & continue'),
              matching: find.byType(ElevatedButton),
            ),
          )
          .height,
      56,
    );
  });

  // There is no profile API yet, so the CTA is off (product bugs #9 and #8). It
  // turns on when a change can be saved.
  testWidgets('Update & continue is disabled; back still works', (
    tester,
  ) async {
    var back = 0;
    await _pump(tester, onBack: () => back++);
    await tester.tap(find.byKey(const ValueKey('edit-back')));
    expect(back, 1);
    await tester.ensureVisible(find.text('Update & continue'));
    final button = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Update & continue'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the sibling question can be answered (local only)', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('sibling-No-on')), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pump();
    expect(find.byKey(const ValueKey('sibling-Yes-on')), findsOneWidget);
  });

  testWidgets('the language shows its name, not the code (en -> English)', (
    tester,
  ) async {
    await _pump(tester, language: 'en');
    expect(find.text('English'), findsOneWidget);
    expect(find.text('en'), findsNothing);
  });

  test('language names', () {
    expect(languageName('hi'), 'Hindi');
    expect(languageName('kn'), 'Kannada');
    expect(languageName('mr'), 'Marathi');
    expect(languageName('pa'), 'Punjabi');
    expect(languageName('EN'), 'English');
    expect(languageName('Hindi'), 'Hindi'); // unknown: shown as it is
  });

  test('the phone number shows only the first and last 2 digits (Figma)', () {
    expect(maskPhone('9876543221'), '98XXXXXX21');
    expect(maskPhone('+91 98765 43221'), '91XXXXXXXX21'); // digits only
    expect(maskPhone(''), '••••••••••'); // the Worker sends none: stay hidden
    expect(maskPhone('1234'), '••••'); // too short to show any digit
  });

  testWidgets('a phone number is shown masked', (tester) async {
    await _pump(tester, phone: '9876543221');
    expect(find.text('98XXXXXX21'), findsOneWidget);
    expect(find.text('9876543221'), findsNothing);
  });
}
