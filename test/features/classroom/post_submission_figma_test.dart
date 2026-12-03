import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_message_content.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_results_cards.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// The frames after the submission (Figma M-C19 to M-C29): texts, the pink
/// bubble and the connection error screen.
void main() {
  final en =
      jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  String t(String k) => en[k] as String;

  test('texts follow Figma (emoji and words)', () {
    expect(t('chatStartQuiz'), 'Let’s start the {unit} Quiz🚀🚀🚀'); // M-C20
    expect(
      t('chatQuizEnd'),
      'Great job, {name}! 🤩 You got {correct} out of {total} right and earned '
      '{points} points 🪙. Keep going, champ! 💃💃💃',
    ); // M-C22 (the product team's copy, 2026-12)
    expect(
      t('chatResultsHi'),
      'Hi {name} 👋🤩,\nI looked at the work you sent me!\n'
      'Here is what I think 👀',
    ); // M-C24
    expect(
      t('chatProTip'),
      contains('I can\'t wait to see what you made! 🤩'),
    ); // M-C25
    expect(
      t('chatWaitingHi'),
      'Hey {name}! 🥳🎉\nThanks for sending me your work.',
    );
    expect(
      t('chatWaitingStill'),
      'I am still checking it and will share my thoughts with you real soon! 🌟',
    );
    expect(
      t('chatWaitingKeep'),
      'Keep completing the activities and share your work to win more! 💎 \n'
      'I will meet you again ✌️ \nByeeee 👋👋',
    ); // M-C29
  });

  Widget wrap(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('the pink bubble is #FAE6E6 (M-C25)', (tester) async {
    await tester.pumpWidget(
      wrap(const ClassTextBubble(text: 'x', isUser: false, isWarning: true)),
    );
    final c = tester.widget<Container>(
      find.ancestor(of: find.text('x'), matching: find.byType(Container)).first,
    );
    expect((c.decoration! as BoxDecoration).color, const Color(0xFFFAE6E6));
  });

  testWidgets(
    'connection error (M-C23): art 280, Heading, Body, Try Again 56',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        wrap(ClassOfflineCard(name: 'Aarav', onRetry: () {})),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('offline-art'))),
        const Size(280, 280),
      );
      final title = tester
          .widget<Text>(find.textContaining('not working right now'))
          .style!;
      expect([title.fontSize, title.fontWeight], [18, FontWeight.w600]);
      final hint = tester
          .widget<Text>(find.textContaining('internet is off'))
          .style!;
      expect([hint.fontSize, hint.fontWeight], [14, FontWeight.w400]);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Try Again'),
                matching: find.byType(ElevatedButton),
              ),
            )
            .height,
        56,
      );
    },
  );
}
