import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_quiz_cards.dart';

/// After every question the chat shows whether the answer was right and what
/// the correct answer is (team request, 2026-11-18). It is a chat message, not a
/// pop-up that disappears: the tester did not see the pop-up.
Future<void> _pump(WidgetTester tester, Map<String, dynamic> data) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClassQuizFeedbackCard(
            message: ClassChatMessage(
              id: '1',
              stepId: 'AF-QUIZ-FEEDBACK',
              sender: ClassChatSender.bot,
              contentType: ClassChatContentType.quizFeedback,
              data: data,
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('a right answer is a short toast, with no repeated answer', (
    tester,
  ) async {
    await _pump(tester, {'isCorrect': true, 'correctOptionText': 'Paris'});
    // Design M-C21: a party emoji and "Correct Answer!" (the points of each
    // answer are not known: the quiz is sent once, at the end).
    expect(find.text('Correct Answer!'), findsOneWidget);
    expect(find.text('🎉'), findsOneWidget);
    // The green answer row already shows which one is right: not said twice.
    expect(find.text('Correct answer: Paris'), findsNothing);
  });

  testWidgets(
    'a wrong answer shows it, and the explanation when there is one',
    (tester) async {
      await _pump(tester, {
        'isCorrect': false,
        'correctOptionText': 'Paris',
        'explanation': 'Paris is the capital.',
      });
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Correct answer: Paris'), findsOneWidget);
      expect(find.text('Paris is the capital.'), findsOneWidget);
    },
  );

  testWidgets('no points are shown: the Worker gives the points (R-41)', (
    tester,
  ) async {
    await _pump(tester, {'isCorrect': true, 'correctOptionText': 'Paris'});
    expect(find.textContaining('points'), findsNothing);
  });

  // Figma M-C21 "Quiz Toast": fill #E4F5EA, radius 20, padding 24, emoji 24,
  // title Heading 18/600. No points line (R-41).
  testWidgets('a right answer looks like the Figma toast', (tester) async {
    await _pump(tester, {'isCorrect': true, 'correctOptionText': 'Paris'});
    final box = tester.widget<Container>(
      find.byKey(const ValueKey('quiz-feedback-box')),
    );
    final deco = box.decoration! as BoxDecoration;
    expect(deco.color, const Color(0xFFE4F5EA));
    expect(deco.borderRadius, BorderRadius.circular(20));
    expect(box.padding, const EdgeInsets.all(24));
    final emoji = tester.widget<Text>(find.text('🎉')).style!;
    expect([emoji.fontSize, emoji.fontWeight], [24, FontWeight.w700]);
    final title = tester.widget<Text>(find.text('Correct Answer!')).style!;
    expect([title.fontSize, title.fontWeight], [18, FontWeight.w600]);
    expect(title.color, const Color(0xFF1C1C21));
  });

  // Figma "Quiz Toast": 300 x 80 (24 padding + the 32 high emoji line).
  testWidgets('a right answer is the 300 x 80 toast of the design', (
    tester,
  ) async {
    await _pump(tester, {'isCorrect': true, 'correctOptionText': 'Paris'});
    final size = tester.getSize(
      find.byKey(const ValueKey('quiz-feedback-box')),
    );
    expect([size.width, size.height], [300, 80]);
  });

  testWidgets('an explanation, when there is one, still shows', (tester) async {
    await _pump(tester, {
      'isCorrect': true,
      'correctOptionText': 'Paris',
      'explanation': 'Paris is the capital.',
    });
    expect(find.text('Paris is the capital.'), findsOneWidget);
  });
}
