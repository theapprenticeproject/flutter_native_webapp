import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_chat_row.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_message_content.dart';

import 'support/chat_harness.dart';

/// Design M-C19 and the others: there are no avatars in the chat, neither TAP
/// Buddy's picture nor a person icon for the student (product bugs #14 and #44).
/// TAP Buddy's bubbles sit on the left edge, the student's on the right.
ClassChatMessage _m(ClassChatSender who) => ClassChatMessage(
  id: '1',
  stepId: 'x',
  sender: who,
  contentType: ClassChatContentType.text,
  text: 'Hello',
);

void main() {
  for (final who in ClassChatSender.values.where(
    (s) => s == ClassChatSender.bot || s == ClassChatSender.user,
  )) {
    testWidgets('${who.name}: no avatar beside the bubble', (tester) async {
      late ChatHarness h;
      await tester.runAsync(() async => h = await ChatHarness.start());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 343,
              child: ClassChatBubbleRow(
                message: _m(who),
                controller: h.controller,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CircleAvatar), findsNothing);
      expect(find.byType(ClipOval), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.person_rounded), findsNothing);

      final box = tester.getRect(find.byType(ClassTextBubble));
      if (who == ClassChatSender.bot) {
        expect(box.left, 0, reason: 'TAP Buddy\'s bubble is on the left edge');
      } else {
        expect(box.right, 343, reason: 'the student\'s bubble is on the right');
      }
      h.controller.dispose();
    });
  }
}
