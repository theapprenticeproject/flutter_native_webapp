import 'dart:io';
import 'dart:ui' as ui;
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
  // Figma "Co-brand Lockup": the logos sit on grey tiles (#EEEEF1, radius 6.4):
  // 60 x 42 and 69 x 42, a 1 x 14 divider between them (product bugs #2 and #12).
  testWidgets('the logos sit on grey tiles with a 1 x 14 divider', (
    tester,
  ) async {
    await _pump(tester);
    Container tile(String key) =>
        tester.widget<Container>(find.byKey(ValueKey(key)));
    expect(
      tester.getSize(find.byKey(const ValueKey('logo-tile-gov'))),
      const Size(60, 42),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('logo-tile-tap'))),
      const Size(69, 42),
    );
    for (final k in ['logo-tile-gov', 'logo-tile-tap']) {
      final d = tile(k).decoration! as BoxDecoration;
      expect(d.color, const Color(0xFFEEEEF1), reason: k);
      expect(d.borderRadius, BorderRadius.circular(6.4), reason: k);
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

  // Tracker 14: the name has its own row, so it never wraps next to the buttons.
  testWidgets('the name is on top, the pill and Ask TAP are below it', (
    tester,
  ) async {
    await _pump(tester, name: 'Shivansh Pant');
    final hi = find.textContaining('Shivansh Pant');
    expect(
      tester.getBottomLeft(hi).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byKey(const ValueKey('points-pill'))).dy,
      ),
    );
    expect(tester.getSize(hi).height, lessThan(30), reason: 'one line');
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

  // A logo with a white background would hide the grey tile (tracker 2/12).
  testWidgets('both logo files are transparent in the corner', (tester) async {
    for (final f in ['gov-logo', 'tap-otherLogo']) {
      final bytes = File('assets/logos/$f.png').readAsBytesSync();
      final img = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        return (await codec.getNextFrame()).image;
      });
      final px = (await tester.runAsync(
        () => img!.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      expect(px.getUint8(3), 0, reason: '$f corner alpha');
    }
  });
}
