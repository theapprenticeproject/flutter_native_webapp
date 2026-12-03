import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_results_cards.dart';
import 'package:tapapp/features/classroom/presentation/widgets/friends_made_row.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// Audit of the class cards against Figma M-C25, M-C27, M-S-01.
Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

TextStyle _style(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text)).style!;

void main() {
  testWidgets('resend card: "Upload a photo" Body 14/400, later button 56', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(ClassResendCard(onAdd: () {}, onLater: () {})),
    );
    final s = _style(tester, 'Upload a photo (JPG or PNG)');
    expect([s.fontSize, s.fontWeight], [14, FontWeight.w400]);
    final later = find.ancestor(
      of: find.text("I'll do it later"),
      matching: find.byType(FilledButton),
    );
    expect(tester.getSize(later).height, 56);
  });

  testWidgets('"See what your friends made" is Caption 12/400', (tester) async {
    await tester.pumpWidget(_wrap(FriendsMadeRow(onTap: () {})));
    final s = _style(tester, 'See what your friends made 👀');
    expect([s.fontSize, s.fontWeight], [12, FontWeight.w400]);
  });

  testWidgets('you-won card: label and points Label Large 16/500, button 56', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ClassYouWonCard(
          image: 'none',
          label: 'You won',
          points: 25,
          buttonLabel: 'Yes Yes Yes 😍',
          onContinue: () {},
        ),
      ),
    );
    for (final t in ['You won', '25']) {
      final s = _style(tester, t);
      expect([s.fontSize, s.fontWeight], [16, FontWeight.w500], reason: t);
    }
    final btn = find.ancestor(
      of: find.text('Yes Yes Yes 😍'),
      matching: find.byType(ElevatedButton),
    );
    expect(tester.getSize(btn).height, 56);
  });
}
