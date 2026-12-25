import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_chat_row.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_typing_indicator.dart';

import 'support/chat_harness.dart';

/// PM, Dec 2026 (waiting.webp) and the Figma "Typing Indicator/mobile": while
/// TAP Buddy "is writing", the chat shows the TAP Buddy face and a grey pill with
/// three dots, on the left. The pill is 64 x 32, #EEEEF1, radius 20; the dots are
/// 8 px, #6E6E7A, 4 apart.
void main() {
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 343, child: child),
      ),
    ),
  );

  testWidgets('the pill is 64 x 32, #EEEEF1, radius 20', (tester) async {
    await tester.pumpWidget(app(const ClassTypingIndicator()));
    final pill = find.byKey(const ValueKey('typing-pill'));
    expect(tester.getSize(pill), const Size(64, 32));
    final d = tester.widget<Container>(pill).decoration! as BoxDecoration;
    expect(d.color, const Color(0xFFEEEEF1));
    expect(d.borderRadius, BorderRadius.circular(20));
  });

  testWidgets('three 8 px dots, #6E6E7A, 4 apart', (tester) async {
    await tester.pumpWidget(app(const ClassTypingIndicator()));
    final dots = find.byKey(const ValueKey('typing-dot'));
    expect(dots, findsNWidgets(3));
    for (final e in dots.evaluate()) {
      final box = tester.widget<Container>(find.byWidget(e.widget));
      expect((box.decoration! as BoxDecoration).color, const Color(0xFF6E6E7A));
    }
    final rects = [for (var i = 0; i < 3; i++) tester.getRect(dots.at(i))];
    // The dots pulse, so the size changes a little: the centres are 12 apart.
    expect(rects[1].center.dx - rects[0].center.dx, 12);
    expect(rects[2].center.dx - rects[1].center.dx, 12);
  });

  testWidgets('the TAP Buddy face (40, light purple) is left of the pill', (
    tester,
  ) async {
    await tester.pumpWidget(app(const ClassTypingIndicator()));
    final avatar = find.byKey(const ValueKey('typing-avatar'));
    expect(tester.getSize(avatar), const Size(40, 40));
    final d = tester.widget<Container>(avatar).decoration! as BoxDecoration;
    expect([d.color, d.shape], [const Color(0xFFE8E8FB), BoxShape.circle]);
    final a = tester.getRect(avatar);
    final p = tester.getRect(find.byKey(const ValueKey('typing-pill')));
    expect(a.left, 0, reason: 'on the left edge, like every TAP Buddy message');
    expect(p.left - a.right, 8);
    expect(p.center.dy, a.center.dy);
  });

  testWidgets('it keeps moving (the dots pulse)', (tester) async {
    await tester.pumpWidget(app(const ClassTypingIndicator()));
    final first = tester.getSize(
      find.byKey(const ValueKey('typing-dot')).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    final later = tester.getSize(
      find.byKey(const ValueKey('typing-dot')).first,
    );
    expect(first, isNot(later));
  });

  testWidgets('a loading message in the chat shows it, on the left', (
    tester,
  ) async {
    final h = (await tester.runAsync(ChatHarness.start))!;
    addTearDown(() => tester.runAsync(h.close));
    await tester.pumpWidget(
      app(
        ClassChatBubbleRow(
          message: ClassChatMessage(
            id: 'l',
            stepId: 'TYPING',
            sender: ClassChatSender.bot,
            contentType: ClassChatContentType.loading,
          ),
          controller: h.controller,
        ),
      ),
    );
    expect(find.byType(ClassTypingIndicator), findsOneWidget);
    expect(tester.getRect(find.byKey(const ValueKey('typing-avatar'))).left, 0);
  });
}
