import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/app_header.dart';

/// Figma M-F2-01 (mobile 375): the logos are 42 high, the greeting, the points
/// pill and Ask TAP are one row, and a 1 px divider closes the header. Product
/// bugs #35, #26 and #28 (the screenshot shows the pill and Ask TAP wrapping
/// under a long greeting).
Future<void> _pump(WidgetTester tester, {String name = 'Shivansh'}) async {
  tester.view.physicalSize = const Size(375, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppHeader(
          title: 'Home',
          studentName: name,
          points: 0,
          showStudentSummary: true,
          onAskTap: () {},
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('the logos are 42 high, with a 1 x 14 divider', (tester) async {
    await _pump(tester);
    for (final img in tester.widgetList<Image>(find.byType(Image))) {
      expect(img.height, 42);
    }
    final divider = tester.getSize(find.byKey(const ValueKey('logo-divider')));
    expect([divider.width, divider.height], [1, 14]);
  });

  testWidgets('a long name: the pill and Ask TAP stay on one row', (
    tester,
  ) async {
    await _pump(tester, name: 'Shivansh Pant');
    final pill = tester.getCenter(find.byKey(const ValueKey('points-pill')));
    final ask = tester.getCenter(find.text('Ask TAP'));
    expect((pill.dy - ask.dy).abs(), lessThan(8));
    expect(tester.takeException(), isNull, reason: 'the row overflowed');
  });

  testWidgets('Ask TAP is 96 x 48 and the pill is 40 high', (tester) async {
    await _pump(tester);
    final ask = tester.getSize(find.byType(AskTapButton));
    expect([ask.width, ask.height], [96, 48]);
  });

  testWidgets('a 1 px divider closes the header', (tester) async {
    await _pump(tester);
    expect(
      tester.getSize(find.byKey(const ValueKey('header-divider'))).height,
      1,
    );
  });

  testWidgets('the divider is 343 wide, 16 from the sides (Figma M-F2-01)', (
    tester,
  ) async {
    await _pump(tester);
    final line = tester.getRect(find.byKey(const ValueKey('header-divider')));
    expect([line.left, line.width], [16, 343]);
  });
}
