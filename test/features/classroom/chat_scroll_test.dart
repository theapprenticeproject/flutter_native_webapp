import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/activity_step.dart';
import 'package:tapapp/features/classroom/presentation/widgets/chat_scroll.dart';

/// Product bug #46: new bubbles come in with a small animation. Bug #34 and #58:
/// the step bar takes the student back to the start of a step.
void main() {
  group('where each step starts in the thread', () {
    test('the first message of a step is its start, and it stays', () {
      final starts = StepStarts()
        ..note(ActivityStep.watch, 'a')
        ..note(ActivityStep.watch, 'b') // a later message of the same step
        ..note(ActivityStep.make, 'c');
      expect(starts.startOf(ActivityStep.watch), 'a');
      expect(starts.startOf(ActivityStep.make), 'c');
      expect(starts.startOf(ActivityStep.quiz), isNull);
    });

    test('sync: a step starts at the first message after it changed', () {
      final starts = StepStarts();
      starts.sync(['a'], ActivityStep.watch, stepChanged: false);
      starts.sync(['a', 'b'], ActivityStep.watch, stepChanged: false);
      starts.sync(['a', 'b', 'c'], ActivityStep.make, stepChanged: true);
      expect(starts.startOf(ActivityStep.watch), 'a');
      expect(starts.startOf(ActivityStep.make), 'c');
    });

    test('sync: a thread replaced by one of the same length is a new thread', () {
      // Watch tapped: the start card is replaced by the video, one message each.
      final starts = StepStarts();
      starts.sync(['start-card'], ActivityStep.watch, stepChanged: false);
      starts.sync(['video'], ActivityStep.watch, stepChanged: false);
      expect(starts.startOf(ActivityStep.watch), 'video');
    });

    test('a restarted thread forgets the starts', () {
      final starts = StepStarts()..note(ActivityStep.watch, 'a');
      starts.clear();
      expect(starts.startOf(ActivityStep.watch), isNull);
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
