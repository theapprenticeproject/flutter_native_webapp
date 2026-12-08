import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/home/presentation/widgets/submission_pending_card.dart';

/// R-4 and R-68: after the work is sent, Home shows "submission pending". The
/// student leaves the app and waits. The text does not change with time (the
/// Figma has no "taking longer" text).
Future<void> _pump(
  WidgetTester tester, {
  bool ready = false,
  VoidCallback? onOpen,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SubmissionPendingCard(
              courseDisplay: 'Science',
              unitName: 'Glowing LED Card',
              ready: ready,
              onOpen: onOpen,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('waiting: says TAP Buddy is looking at the work', (tester) async {
    await _pump(tester);
    expect(find.text('Glowing LED Card'), findsOneWidget);
    expect(find.text('Pending: Feedback'), findsOneWidget);
    expect(find.textContaining("I'm looking at your work"), findsOneWidget);
    expect(find.textContaining('longer than expected'), findsNothing);
  });

  testWidgets('it has no button, and no technical text', (tester) async {
    await _pump(tester);
    expect(find.text('Check again'), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('waiting says points come after the feedback (R-75)', (
    tester,
  ) async {
    await _pump(tester);
    expect(
      find.textContaining('Points will be provided after feedback'),
      findsOneWidget,
    );
  });

  testWidgets('ready: the feedback is ready, and the button opens it', (
    tester,
  ) async {
    var opened = 0;
    await _pump(tester, ready: true, onOpen: () => opened++);

    expect(find.textContaining('feedback is ready'), findsOneWidget);
    expect(find.text('Pending: Feedback'), findsNothing);
    expect(find.text('Check again'), findsNothing);

    await tester.tap(find.text('See feedback'));
    expect(opened, 1);
  });
}
