import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/profile_switcher.dart';

/// Figma "Switch Profile Bar/mobile" (M-ME-01): 72 high, the text is Body 14
/// regular, and "Switch profile" is a 48 high purple button, radius 12, with a
/// Label Large label. Product bug #42.
void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SwitchProfileBar(studentName: 'Aarav', onSwitchDialog: () {}),
        ),
      ),
    );
  }

  testWidgets('the bar is 72 high, text and button on one row', (tester) async {
    await pump(tester);
    expect(tester.getSize(find.byType(SwitchProfileBar)).height, 72);
    final text = tester.getCenter(find.textContaining('Not Aarav'));
    final button = tester.getCenter(find.text('Switch profile'));
    expect((text.dy - button.dy).abs(), lessThan(4));
    final style = tester.widget<Text>(find.textContaining('Not Aarav')).style!;
    expect([style.fontSize, style.fontWeight], [14, FontWeight.w400]);
  });

  testWidgets('the button is 48 high, radius 12, white Label Large', (
    tester,
  ) async {
    await pump(tester);
    final button = find.byType(FilledButton);
    expect(tester.getSize(button).height, 48);
    expect(tester.getSize(button).width, closeTo(137, 6));
    final shape =
        tester.widget<FilledButton>(button).style!.shape!.resolve({})
            as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(12));
    final label = tester.widget<Text>(find.text('Switch profile')).style!;
    expect([label.fontSize, label.fontWeight], [16, FontWeight.w500]);
    expect(label.color, Colors.white);
  });
}
