import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_submitted_preview.dart';
import 'package:tapapp/features/classroom/presentation/widgets/submission_confirm_dialog.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';

/// Design M-S-03 (check the work before it is sent) and M-S-04 ("Sending… 60%").
void main() {
  testWidgets('the confirm screen: Send and Change file', (tester) async {
    var sent = 0;
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubmissionConfirmDialog(
            title: 'Get Ready For ScratchJr',
            bytes: null,
            isVideo: false,
            onSend: () => sent++,
            onChange: () => changed++,
            onClose: () {},
          ),
        ),
      ),
    );
    expect(find.text('Check your work before sending'), findsOneWidget);
    expect(find.text('Photo · right kind for this activity'), findsOneWidget);
    await tester.tap(find.text('Send to TAP Buddy'));
    await tester.tap(find.text('Change file'));
    expect([sent, changed], [1, 1]);
  });

  testWidgets('the preview shows "Sending… 60%" while the upload runs', (
    tester,
  ) async {
    final progress = ValueNotifier<double?>(0.6);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClassSubmittedPreview(
            bytes: Uint8List(0),
            isVideo: true,
            progress: progress,
          ),
        ),
      ),
    );
    expect(find.text('Sending… 60%'), findsOneWidget);
    progress.value = null;
    await tester.pump();
    expect(find.textContaining('Sending'), findsNothing);
  });

  // Figma M-S-03: a close button, the activity title above the heading, a tag
  // that fits its text, and two 56 high buttons. Product bug #49.
  group('the Figma upload preview (M-S-03)', () {
    var closed = 0;
    Future<void> pump(WidgetTester tester) async {
      closed = 0;
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubmissionConfirmDialog(
              title: 'Get Ready For ScratchJr',
              bytes: null,
              isVideo: false,
              onSend: () {},
              onChange: () {},
              onClose: () => closed++,
            ),
          ),
        ),
      );
    }

    testWidgets('the activity title is above the heading, in capitals', (
      tester,
    ) async {
      await pump(tester);
      final eyebrow = find.text('GET READY FOR SCRATCHJR');
      final heading = find.text('Check your work before sending');
      expect(eyebrow, findsOneWidget);
      expect(
        tester.getTopLeft(eyebrow).dy,
        lessThan(tester.getTopLeft(heading).dy),
      );
      final e = tester.widget<Text>(eyebrow).style!;
      expect([e.fontSize, e.fontWeight], [12, FontWeight.w500]);
      expect(e.color, const Color(0xFF3E3EA8));
      final h = tester.widget<Text>(heading).style!;
      expect([h.fontSize, h.fontWeight], [18, FontWeight.w600]);
    });

    testWidgets('a 48 round close button with the Figma icon', (tester) async {
      await pump(tester);
      final close = find.byKey(const ValueKey('preview-close'));
      expect(tester.getSize(close), const Size(48, 48));
      expect(tester.getTopLeft(close), const Offset(16, 12));
      expect(
        tester
            .widgetList<AppIcon>(
              find.descendant(of: close, matching: find.byType(AppIcon)),
            )
            .single
            .asset,
        AppIcons.close,
      );
      await tester.tap(close);
      expect(closed, 1);
    });

    testWidgets('the format tag fits its text, #E4F5EA, green label', (
      tester,
    ) async {
      await pump(tester);
      final tag = find.byKey(const ValueKey('format-tag'));
      expect(tester.getSize(tag).width, lessThan(343));
      expect(tester.getSize(tag).height, 32);
      final d = tester.widget<Container>(tag).decoration! as BoxDecoration;
      expect(d.color, const Color(0xFFE4F5EA));
      final t = tester
          .widget<Text>(find.text('Photo · right kind for this activity'))
          .style!;
      expect([t.fontSize, t.fontWeight], [14, FontWeight.w500]);
      expect(t.color, const Color(0xFF1F7A49));
    });

    testWidgets('both buttons are 56 high, 16 from the sides', (tester) async {
      await pump(tester);
      final send = tester.getRect(find.byType(ElevatedButton));
      final change = tester.getRect(find.byType(FilledButton));
      expect([send.height, change.height], [56, 56]);
      expect([send.left, send.right], [16, 359]);
      expect([change.left, change.right], [16, 359]);
    });
  });
}
