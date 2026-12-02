import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/chat_scroll.dart';

/// Product bug #46: a new step starts right under the stepper (the old messages
/// scroll out above), and new bubbles come in with a small animation.
void main() {
  group('where the chat scrolls to', () {
    test('no new step: to the bottom', () {
      expect(chatScrollTarget(max: 900, stepTop: null), 900);
    });

    test('a short step: the bottom, the step cannot reach the top yet', () {
      expect(chatScrollTarget(max: 400, stepTop: 650), 400);
    });

    test('a long step: stop where its first message is under the stepper', () {
      expect(chatScrollTarget(max: 900, stepTop: 600), 600);
    });

    test('never above the top', () {
      expect(chatScrollTarget(max: 900, stepTop: -20), 0);
    });
  });

  group('a bubble coming in', () {
    Widget app(bool animate) => MaterialApp(
      home: ChatAppear(animate: animate, child: const Text('hello')),
    );
    double opacity(WidgetTester t) =>
        t.widget<Opacity>(find.byType(Opacity)).opacity;

    testWidgets('fades in', (tester) async {
      await tester.pumpWidget(app(true));
      expect(opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacity(tester), 1);
    });

    testWidgets('a bubble that was seen before shows at once', (tester) async {
      await tester.pumpWidget(app(false));
      expect(opacity(tester), 1);
    });
  });
}
