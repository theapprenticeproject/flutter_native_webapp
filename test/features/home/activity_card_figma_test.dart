import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/home/presentation/widgets/activity_card.dart';

/// Figma M-F2-01 (mobile 375), "Activity card": 343 wide, radius 20, a 1 px
/// border, padding 16, gap 16. The picture is 309 x 176 with radius 14. The text
/// block has 8 padding at the sides and the chip 12 under the title. The button is
/// 56 high. The "ghost card" behind it is 319 wide, 12 in from each side, and
/// shows 10 px above the card. Product bug #28: the second card stuck out past the
/// right edge, and the card had an uneven gap above the button.
Future<void> _pump(WidgetTester tester, {Widget? chip}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 343,
              child: ActivityCard(
                title: 'Introduction to animation world',
                buttonLabel: 'Start Activity',
                onPressed: () {},
                chip: chip,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  const chip = SizedBox(key: ValueKey('chip'), width: 119, height: 32);

  testWidgets('the card and its ghost stay inside the 343', (tester) async {
    await _pump(tester, chip: chip);
    expect(tester.takeException(), isNull);
    final all = tester.getRect(find.byType(ActivityCard));
    expect(all.left, 0);
    expect(all.right, 343);
    final ghost = tester.getRect(find.byKey(const ValueKey('card-ghost')));
    expect(ghost.left, 12);
    expect(ghost.right, 343 - 12);
  });

  testWidgets('the ghost shows 10 px above the card', (tester) async {
    await _pump(tester, chip: chip);
    final card = tester.getRect(find.byKey(const ValueKey('activity-card')));
    final ghost = tester.getRect(find.byKey(const ValueKey('card-ghost')));
    expect(card.top - ghost.top, 10);
    expect(card.width, 343);
  });

  testWidgets('radius 20 and a 1 px border #DEDEE3', (tester) async {
    await _pump(tester, chip: chip);
    for (final key in ['activity-card', 'card-ghost']) {
      final box = tester.widget<Container>(find.byKey(ValueKey(key)));
      final d = box.decoration! as BoxDecoration;
      expect(d.borderRadius, BorderRadius.circular(20), reason: key);
      expect(d.border, Border.all(color: const Color(0xFFDEDEE3)), reason: key);
    }
  });

  testWidgets('padding 16: the picture is 309 x 176 with radius 14', (
    tester,
  ) async {
    await _pump(tester, chip: chip);
    final card = tester.getRect(find.byKey(const ValueKey('activity-card')));
    final thumb = tester.getRect(find.byKey(const ValueKey('activity-thumb')));
    expect(thumb.left - card.left, 17); // 1 px border + 16
    expect(thumb.top - card.top, 17);
    expect([thumb.width, thumb.height], [309, 176]);
    final box = tester.widget<Container>(
      find.byKey(const ValueKey('activity-thumb')),
    );
    expect(
      (box.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(14),
    );
  });

  testWidgets('gap 16 from the picture to the title, text inset 8', (
    tester,
  ) async {
    await _pump(tester, chip: chip);
    final thumb = tester.getRect(find.byKey(const ValueKey('activity-thumb')));
    final title = tester.getRect(find.text('Introduction to animation world'));
    expect(title.top - thumb.bottom, 16);
    expect(title.left - thumb.left, 8);
  });

  testWidgets(
    'the chip is 12 under the title; the button is 16 under the text',
    (tester) async {
      await _pump(tester, chip: chip);
      final title = tester.getRect(
        find.text('Introduction to animation world'),
      );
      final chipBox = tester.getRect(find.byKey(const ValueKey('chip')));
      expect(chipBox.top - title.bottom, closeTo(12, 1));
      final button = tester.getRect(find.byType(ElevatedButton));
      expect(button.top - chipBox.bottom, 16);
      expect(button.height, 56);
    },
  );

  testWidgets('the card ends 17 under the button, with no empty gap', (
    tester,
  ) async {
    await _pump(tester, chip: chip);
    final card = tester.getRect(find.byKey(const ValueKey('activity-card')));
    final button = tester.getRect(find.byType(ElevatedButton));
    expect(card.bottom - button.bottom, 17);
  });

  testWidgets('the title is Figma Title: 24 / 32, bold', (tester) async {
    await _pump(tester, chip: chip);
    final style = tester
        .widget<Text>(find.text('Introduction to animation world'))
        .style!;
    expect([style.fontSize, style.fontWeight], [24, FontWeight.w700]);
    expect(style.height, 32 / 24);
  });
}
