import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_video_prompt.dart';
import 'package:tapapp/shared/text/emoji_text.dart';

/// The text above the video ("Watch the video by clicking on the link below…")
/// was cut off at the right edge of a narrow phone: it sat in a Row that gave it
/// no width limit, so it never wrapped.
void main() {
  const text =
      'Watch the video by clicking on the link below📹 and earn *10 points*🪙\n\n'
      'Click here 👇👇👇';

  for (final width in [280.0, 320.0, 412.0]) {
    testWidgets('a long text wraps inside a $width wide screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: const ClassVideoPrompt(text: text),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'no overflow');
      final bubble = tester.getSize(find.byType(ClassVideoPrompt));
      expect(bubble.width, lessThanOrEqualTo(width));
      final lineBox = tester.getSize(find.byType(EmojiText));
      expect(
        lineBox.width,
        lessThanOrEqualTo(width - 28),
        reason: 'the text stays inside the bubble padding',
      );
    });
  }

  // PM: the same as every other TAP Buddy bubble (Figma "Message Bubble/mobile",
  // M-C03): 300 wide, radius 20, padding 16 and 12, Body Large text (16/24).
  group('looks like every TAP Buddy bubble', () {
    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 343, child: ClassVideoPrompt(text: text)),
          ),
        ),
      ),
    );

    testWidgets('300 wide, on the left', (tester) async {
      await pump(tester);
      // The coloured bubble (the widget itself is as wide as its row).
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(ClassVideoPrompt),
              matching: find.byType(Container),
            )
            .first,
      );
      expect([box.left, box.width], [0, 300]);
    });

    testWidgets('radius 20, grey #EEEEF1, padding 16 and 12', (tester) async {
      await pump(tester);
      final c = tester.widget<Container>(
        find.descendant(
          of: find.byType(ClassVideoPrompt),
          matching: find.byType(Container),
        ),
      );
      final d = c.decoration! as BoxDecoration;
      expect(d.borderRadius, BorderRadius.circular(20));
      expect(d.color, const Color(0xFFEEEEF1));
      expect(
        c.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );
    });

    testWidgets('the text is Body Large: 16, regular, line 24', (tester) async {
      await pump(tester);
      final style = tester.widget<EmojiText>(find.byType(EmojiText)).style;
      expect([style.fontSize, style.fontWeight], [16, FontWeight.w400]);
      expect(style.height, 24 / 16);
    });
  });
}
