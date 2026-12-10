import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/dashed_circle.dart';

/// Figma: the skipped "Make (later)" step and the project that waits for a
/// redo have a dashed ring (24 dot: 1.5 px, dash 3 gap 2; node ring: 3 px,
/// dash 6 gap 4).
void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('is the given size and shows its child', (tester) async {
    await pump(
      tester,
      const DashedCircle(
        key: ValueKey('c'),
        size: 24,
        color: Color(0xFFE8A13B),
        child: Text('2'),
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('c'))), const Size(24, 24));
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('draws the ring as many short dashes in its colour', (
    tester,
  ) async {
    await pump(
      tester,
      const DashedCircle(
        key: ValueKey('c'),
        size: 96,
        color: Color(0xFF5B5BD6),
        strokeWidth: 3,
        dash: 6,
        gap: 4,
      ),
    );
    final render = tester.renderObject(
      find.descendant(
        of: find.byKey(const ValueKey('c')),
        matching: find.byType(CustomPaint),
      ),
    );
    // about 291 px around, one dash every 10: many separate paths
    expect(
      render,
      paints
        ..path(color: const Color(0xFF5B5BD6), strokeWidth: 3)
        ..path(color: const Color(0xFF5B5BD6), strokeWidth: 3)
        ..path(color: const Color(0xFF5B5BD6), strokeWidth: 3),
    );
  });

  testWidgets('has a fill colour inside the ring', (tester) async {
    await pump(
      tester,
      const DashedCircle(
        key: ValueKey('c'),
        size: 24,
        color: Color(0xFFE8A13B),
        fill: Color(0xFFFCEFD6),
      ),
    );
    final d =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byKey(const ValueKey('c')),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect([d.color, d.shape], [const Color(0xFFFCEFD6), BoxShape.circle]);
  });
}
