import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/home/presentation/widgets/send_project_card.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// R-4: the Home card "send project". v1 has no timer on an activity (R-72) and
/// no gems (R-39). The card once showed made-up text under the button:
/// "Send in 2days 15hrs and earn extra 2💎".
void main() {
  testWidgets('shows the button and no made-up timer or gems', (tester) async {
    var sent = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SendProjectCard(
              courseDisplay: 'Science',
              unitName: 'Glowing LED Card',
              onSend: () => sent++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Send your work'), findsOneWidget);
    await tester.tap(find.text('Send your work'));
    expect(sent, 1);

    for (final word in [
      'Send in',
      'days',
      'hrs',
      '💎',
      'extra',
      'earn extra',
    ]) {
      expect(find.textContaining(word), findsNothing, reason: word);
    }
    expect(find.textContaining('Glowing LED Card'), findsOneWidget);
  });

  // Product team (9 Dec, copy sheet TXT-0129): the Home button says "Send your
  // work", and the Hindi is the sheet's.
  test('the Home button text, in English and Hindi', () {
    expect(
      lookupAppLocalizations(const Locale('en')).homeSendProject,
      'Send your work',
    );
    expect(
      lookupAppLocalizations(const Locale('hi')).homeSendProject,
      'अपना काम भेजो',
    );
  });

  test('no screen in lib/ has a made-up deadline or a gem', () {
    final found = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('/onboarding/')) continue; // removed with onboarding
      // Chat words live in the ARB: the Figma waiting message (M-C29) has a 💎.
      if (f.path.contains('/l10n/')) continue;
      final text = f.readAsStringSync();
      if (text.contains('💎') ||
          RegExp(r"'\d+\s*days?\s*\d*\s*hrs").hasMatch(text)) {
        found.add(f.path);
      }
    }
    expect(found, isEmpty);
  });
}
