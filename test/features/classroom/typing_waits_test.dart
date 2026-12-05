import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/models/class_chat_message_model.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_card_shell.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_message_content.dart';
import 'package:tapapp/features/classroom/presentation/widgets/class_typing_indicator.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

import 'support/chat_harness.dart';

/// Figma M-S-07 and M-S-09 (the pink lines) and the PM's waiting.webp: in the
/// make step, TAP Buddy "writes" before the first bubble, between the bubble and
/// the task card, between the card and the "Add my work" box, and between that
/// box and "I'll do it later". The marker goes when the next part comes up.
void main() {
  group('the chat (controller)', () {
    late ChatHarness h;
    setUp(() async => h = await ChatHarness.start());
    tearDown(() async => h.close());

    int at(String stepId) => h.thread.indexWhere((m) => m.stepId == stepId);

    test(
      'typing before the first bubble, and between the bubble and the card',
      () async {
        h.controller.openVideo();
        await h.controller.markVideoWatched();
        h.controller.continueCheckpoint('video_reward');

        await h.until(() => h.has('TYPING'));
        expect(
          h.has('AF-006'),
          isFalse,
          reason: 'the bubble waits for the marker',
        );

        await h.until(() => h.has('AF-006'));
        expect(
          at('TYPING'),
          greaterThan(at('AF-006')),
          reason: 'a marker again, under the bubble, before the card',
        );
        expect(h.has('AF-007'), isFalse);

        await h.until(() => h.has('AF-007'));
        expect(
          h.has('TYPING'),
          isFalse,
          reason: 'it goes when the card comes up',
        );
        expect(at('AF-006'), lessThan(at('AF-007')));
      },
    );

    test('there is only ever one marker', () async {
      h.controller.openVideo();
      await h.controller.markVideoWatched();
      h.controller.continueCheckpoint('video_reward');
      await h.until(() => h.has('AF-007'));
      expect(h.thread.where((m) => m.stepId == 'TYPING'), isEmpty);
    });
  });

  group('the task card', () {
    late ChatHarness h;

    /// The real work step of the controller (so it is waiting for the answer),
    /// or, for another kind of task, a hand-made message.
    Future<void> pump(WidgetTester tester, {String? subTypes}) async {
      h = (await tester.runAsync(ChatHarness.start))!;
      addTearDown(() => tester.runAsync(h.close));
      tester.view.physicalSize = const Size(375, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      ClassChatMessage message;
      if (subTypes == null) {
        await tester.runAsync(() async {
          h.controller.openVideo();
          await h.controller.markVideoWatched();
          h.controller.continueCheckpoint('video_reward');
          await h.until(() => h.has('AF-007'));
        });
        message = h.thread.firstWhere((m) => m.stepId == 'AF-007');
      } else {
        message = ClassChatMessage(
          id: 's',
          stepId: 'AF-007',
          sender: ClassChatSender.bot,
          contentType: ClassChatContentType.submission,
          data: {
            'assignmentName': 'Butterfly',
            'unguidedText': 'Make a butterfly in a green garden.',
            'guidedText': 'Make a butterfly in a green garden.',
            'subTypes': subTypes,
            'submissionKind': subTypes,
            'stepNumber': 1,
            'stepTotal': 1,
          },
        );
      }
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ClassMessageContent(
                message: message,
                controller: h.controller,
                isUser: false,
              ),
            ),
          ),
        ),
      );
    }

    final pause = const Duration(milliseconds: 60); // the harness uses 50

    testWidgets('the task first, then the box, then the later button', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(ClassCardShell), findsOneWidget, reason: 'the task');
      expect(find.text('Add my work 📷'), findsNothing);
      expect(find.byType(ClassTypingIndicator), findsOneWidget);

      await tester.pump(pause);
      expect(find.text('Add my work 📷'), findsOneWidget);
      expect(find.textContaining("I'll do it later"), findsNothing);
      expect(
        find.byType(ClassTypingIndicator),
        findsOneWidget,
        reason: 'a marker again before the last part',
      );

      await tester.pump(pause);
      expect(find.textContaining("I'll do it later"), findsOneWidget);
      expect(
        find.byType(ClassTypingIndicator),
        findsNothing,
        reason: 'it goes when the last part comes up',
      );
    });

    testWidgets('a text task has no waiting: it is shown at once', (
      tester,
    ) async {
      await pump(tester, subTypes: 'text');
      expect(find.byType(ClassTypingIndicator), findsNothing);
    });
  });
}
