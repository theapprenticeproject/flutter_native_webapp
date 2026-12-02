import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_section_checkpoint.dart';

/// Figma M-C01: the intro text and the Watch button are both 343 wide, 16 from
/// the edges of a 375 screen. On a wider phone they stay 343 wide and in the
/// middle, and the text is not wider than the button. Product bug #31 (the text
/// ran to the edges while the button was narrower).
const _text =
    "Today we're going to play with Introduction to animation world!\n"
    'Watch a short video, then make your own project.';

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ClassSectionCheckpoint(
          kind: ClassSectionCheckpointKind.video,
          text: _text,
          buttonLabel: 'Watch',
          onPressed: () {},
          fillAvailableHeight: true,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final width in [375.0, 412.0, 430.0]) {
    testWidgets(
      '$width wide: the text and the button have the same width and edges',
      (tester) async {
        await _pump(tester, width);
        final text = tester.getRect(find.text(_text));
        final button = tester.getRect(find.byType(ElevatedButton));
        expect(button.width, 343);
        expect(
          text.width,
          343,
          reason: 'the text is not wider than the button',
        );
        expect(text.left, button.left);
        expect(button.left, (width - 343) / 2);
      },
    );
  }
}
