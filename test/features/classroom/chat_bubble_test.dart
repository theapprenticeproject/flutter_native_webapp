import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_message_content.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';

/// Figma "Message Bubble/mobile": Body Large (16, regular, line 24), radius 20,
/// padding 12 / 16, at most 300 wide. QA: bot 14 and student 15 in the same
/// chat (#38, #57, #60), the bot bubble was full width (#15), pointed corner (#50).
void main() {
  // The coloured box itself (the widget around it takes the whole row).
  final bubbleBox = find
      .descendant(
        of: find.byType(ClassTextBubble),
        matching: find.byType(Container),
      )
      .first;

  Future<void> pump(WidgetTester t, {required bool isUser, String? text}) =>
      t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 343,
                child: ClassTextBubble(text: text ?? 'Hello', isUser: isUser),
              ),
            ),
          ),
        ),
      );

  for (final isUser in [false, true]) {
    final who = isUser ? 'student' : 'TAP Buddy';

    testWidgets('$who: text is Body Large', (tester) async {
      await pump(tester, isUser: isUser);
      final style = tester.widget<Text>(find.text('Hello')).style!;
      expect(style.fontSize, 16);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.height, 24 / 16);
    });

    testWidgets('$who: radius 20 on every corner', (tester) async {
      await pump(tester, isUser: isUser);
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(ClassTextBubble),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (box.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(20),
      );
    });
  }

  testWidgets('a TAP Buddy message is not full width', (tester) async {
    await pump(tester, isUser: false);
    expect(tester.getSize(bubbleBox).width, lessThan(343));
  });

  testWidgets('a long TAP Buddy message is 300 wide', (tester) async {
    await pump(tester, isUser: false, text: 'word ' * 80);
    expect(tester.getSize(bubbleBox).width, 300);
  });

  // Tracker (aarna.0 #9, PM: "keep the width of the chat bubbles uniform"): in
  // the Figma every TAP Buddy bubble is 300 wide, short or long.
  testWidgets('a short and a long TAP Buddy message are the same width', (
    tester,
  ) async {
    await pump(tester, isUser: false, text: 'Hi');
    final short = tester.getSize(bubbleBox).width;
    await pump(tester, isUser: false, text: 'word ' * 80);
    expect([short, tester.getSize(bubbleBox).width], [300, 300]);
  });

  testWidgets('on a narrow phone the bubble shrinks to fit, with no overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 280,
              child: ClassTextBubble(text: 'Hi', isUser: false),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(bubbleBox).width, 280);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the student\'s bubble is #E4F5EA with a grey double tick', (
    tester,
  ) async {
    await pump(tester, isUser: true);
    final box = tester.widget<Container>(bubbleBox);
    expect((box.decoration! as BoxDecoration).color, const Color(0xFFE4F5EA));
    final tick = tester.widget<AppIcon>(
      find.descendant(
        of: find.byType(ClassTextBubble),
        matching: find.byType(AppIcon),
      ),
    );
    expect(tick.asset, AppIcons.checkDouble);
    expect(tick.color, const Color(0xFFC3C3CC)); // Figma border-strong
    expect(tick.size, 16);
  });

  testWidgets('TAP Buddy\'s bubble has no tick', (tester) async {
    await pump(tester, isUser: false);
    expect(find.byType(AppIcon), findsNothing);
  });
}
