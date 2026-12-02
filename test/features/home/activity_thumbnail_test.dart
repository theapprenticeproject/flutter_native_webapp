import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/home/presentation/widgets/activity_card.dart';

/// Product bug #35: the Home card shows the picture YouTube has for the video.
Future<void> _pump(WidgetTester tester, String? url) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: ActivityCard(
          title: 'Intro',
          buttonLabel: 'Start Activity',
          onPressed: () {},
          thumbnailUrl: url,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a picture from the address it is given', (tester) async {
    await _pump(tester, 'https://img.youtube.com/vi/abc/hqdefault.jpg');
    final image = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const ValueKey('activity-thumb')),
        matching: find.byType(Image),
      ),
    );
    expect(
      (image.image as NetworkImage).url,
      'https://img.youtube.com/vi/abc/hqdefault.jpg',
    );
  });

  testWidgets('no address: the grey tile, no picture', (tester) async {
    for (final url in [null, '']) {
      await _pump(tester, url);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('activity-thumb')),
          matching: find.byType(Image),
        ),
        findsNothing,
        reason: 'for "$url"',
      );
    }
  });
}
