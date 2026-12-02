import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/picture_badge.dart';

/// R-69: a small badge on every screen of the activity shows 0/4 up to 4/4.
Future<void> _pump(
  WidgetTester tester,
  int pieces, {
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: PictureBadge(pieces: pieces, onTap: onTap),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows n/4 for every count', (tester) async {
    for (final n in [0, 1, 2, 3, 4]) {
      await _pump(tester, n);
      expect(find.text('$n/4'), findsOneWidget, reason: 'for $n pieces');
    }
  });

  testWidgets('a count outside 0 to 4 is kept inside the range', (
    tester,
  ) async {
    await _pump(tester, 7);
    expect(find.text('4/4'), findsOneWidget);
    await _pump(tester, -1);
    expect(find.text('0/4'), findsOneWidget);
  });

  testWidgets('says what it is for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, 2);
    expect(
      find.bySemanticsLabel(RegExp(r"Today's picture, 2 of 4")),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping the badge opens the picture', (tester) async {
    var taps = 0;
    await _pump(tester, 2, onTap: () => taps++);
    await tester.tap(find.text('2/4'));
    expect(taps, 1);
  });

  // Product bug #44.4: the "n/4" pill is Figma's Caption (12, regular), 36 x 24.
  testWidgets('the n/4 text is Caption: 12, regular, line 16', (tester) async {
    await _pump(tester, 2);
    final style = tester.widget<Text>(find.text('2/4')).style!;
    expect(style.fontSize, 12);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.height, 16 / 12);
    expect(style.color, Colors.white);
  });

  testWidgets('the pill is 36 wide and 24 high for "2/4" (Figma Badge)', (
    tester,
  ) async {
    await _pump(tester, 2);
    final pill = find.ancestor(
      of: find.text('2/4'),
      matching: find.byType(Container),
    );
    final size = tester.getSize(pill.first);
    expect(size.height, 24);
    expect(
      size.width,
      closeTo(36, 6),
    ); // the text width differs a little by font
  });

  // Product bug #45: the Figma shadow of the Picture FAB.
  testWidgets('the badge has the Figma shadow: #1C1C21 16%, 0 / 4, blur 16', (
    tester,
  ) async {
    await _pump(tester, 2);
    final shadows = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .expand((d) => d.boxShadow ?? const <BoxShadow>[])
        .toList();
    expect(shadows, hasLength(1));
    expect(shadows.single.color, const Color(0x291C1C21));
    expect(shadows.single.offset, const Offset(0, 4));
    expect(shadows.single.blurRadius, 16);
    expect(shadows.single.spreadRadius, 0);
  });
}
