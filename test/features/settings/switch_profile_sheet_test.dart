import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/auth/auth_provider.dart';
import 'package:tapapp/domain/auth/redeemed_student.dart';
import 'package:tapapp/domain/program_content/program_content_provider.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';
import 'package:tapapp/shared/widgets/profile_switcher.dart';

/// R-34: the student switches profile without signing in again. The list is the
/// students saved at login. It needs no phone number and makes no request.
RedeemedStudent _s(String id, String name, String grade) =>
    RedeemedStudent(studentId: id, name: name, grade: grade);

Future<List<RedeemedStudent>> _pump(
  WidgetTester tester, {
  required List<RedeemedStudent> roster,
  String? active,
}) async {
  final picked = <RedeemedStudent>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        linkRosterProvider.overrideWith((ref) async => roster),
        courseVerticalByIdProvider.overrideWith((ref) async => {}),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SwitchProfileSheet(
            activeLearnerId: active,
            onProfileSelected: (s) async => picked.add(s),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return picked;
}

void main() {
  testWidgets('lists the students from login and marks the active one', (
    tester,
  ) async {
    await _pump(
      tester,
      roster: [_s('S1', 'Durva', '5'), _s('S2', 'Manu', '8')],
      active: 'S1',
    );
    expect(find.text('Durva'), findsOneWidget);
    expect(find.text('Manu'), findsOneWidget);
    expect(find.text('Selected'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget); // Figma M-ME-05
    expect(find.textContaining('phone'), findsNothing);
  });

  testWidgets('Select only marks the row; Continue passes the student on', (
    tester,
  ) async {
    final picked = await _pump(
      tester,
      roster: [_s('S1', 'Durva', '5'), _s('S2', 'Manu', '8')],
      active: 'S1',
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(picked, isEmpty); // nothing happens before Continue
    expect(find.text('Selected'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget); // Durva is now the other row
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(picked.single.studentId, 'S2');
  });

  testWidgets('Continue with the same student closes the sheet, no switch', (
    tester,
  ) async {
    final picked = <RedeemedStudent>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          linkRosterProvider.overrideWith(
            (ref) async => [_s('S1', 'Durva', '5'), _s('S2', 'Manu', '8')],
          ),
          courseVerticalByIdProvider.overrideWith((ref) async => {}),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: SwitchProfileSheet(
                        activeLearnerId: 'S1',
                        onProfileSelected: (s) async => picked.add(s),
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsNothing); // closed
    expect(picked, isEmpty);
  });

  testWidgets('an empty list says so in plain words', (tester) async {
    await _pump(tester, roster: const []);
    expect(find.textContaining('No student profiles'), findsOneWidget);
  });

  // Figma "Switch Profile Sheet/mobile" and "Sibling Switch Row/mobile v2"
  // (M-ME-05). Product bug #42.
  group('the Figma sheet', () {
    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      await _pump(
        tester,
        roster: [_s('S1', 'Aarav Kumar', '4'), _s('S2', 'Ajay Kumar', '8')],
        active: 'S1',
      );
    }

    testWidgets('a grabber, a Title, the prompt and a round close button', (
      tester,
    ) async {
      await pump(tester);
      final grabber = tester.getSize(
        find.byKey(const ValueKey('sheet-grabber')),
      );
      expect([grabber.width, grabber.height], [40, 4]);
      final title = tester.widget<Text>(find.text('Switch Profile')).style!;
      expect([title.fontSize, title.fontWeight], [24, FontWeight.w700]);
      final prompt = tester
          .widget<Text>(find.text('Hi Champ, please select who I will talk to'))
          .style!;
      expect([prompt.fontSize, prompt.fontWeight], [12, FontWeight.w400]);
      expect(prompt.color, const Color(0xFF6E6E7A));
      final close = find.byKey(const ValueKey('sheet-close'));
      expect(tester.getSize(close), const Size(44, 44));
      expect(
        tester
            .widgetList<AppIcon>(
              find.descendant(of: close, matching: find.byType(AppIcon)),
            )
            .single
            .asset,
        AppIcons.close,
      );
    });

    testWidgets('the selected row is light purple, the other is white', (
      tester,
    ) async {
      await pump(tester);
      BoxDecoration row(String name) {
        final box = find.ancestor(
          of: find.text(name),
          matching: find.byKey(const ValueKey('profile-row')),
        );
        return tester.widget<Container>(box).decoration! as BoxDecoration;
      }

      expect(row('Aarav Kumar').color, const Color(0xFFE8E8FB));
      expect(row('Ajay Kumar').color, Colors.white);
      expect(row('Aarav Kumar').borderRadius, BorderRadius.circular(12));
    });

    // Figma "Sibling Switch Row/mobile v2": the selected row has a 2 px purple
    // outline and its "Selected" chip a 1 px purple outline; the other row and chip
    // have a 1 px grey outline (product bug #10).
    testWidgets('the selected row and chip are outlined in purple', (
      tester,
    ) async {
      await pump(tester);
      Border border(Finder f) =>
          ((tester.widget<Container>(f).decoration! as BoxDecoration).border!)
              as Border;
      final selectedRow = find.ancestor(
        of: find.text('Aarav Kumar'),
        matching: find.byKey(const ValueKey('profile-row')),
      );
      final otherRow = find.ancestor(
        of: find.text('Ajay Kumar'),
        matching: find.byKey(const ValueKey('profile-row')),
      );
      expect(border(selectedRow).top.width, 2);
      expect(border(selectedRow).top.color, const Color(0xFF5B5BD6));
      expect(border(otherRow).top.width, 1);
      expect(border(otherRow).top.color, const Color(0xFFDEDEE3));
      Border chip(String label) => border(
        find
            .ancestor(of: find.text(label), matching: find.byType(Container))
            .first,
      );
      expect(chip('Selected').top.width, 1);
      expect(chip('Selected').top.color, const Color(0xFF5B5BD6));
      expect(chip('Select').top.color, const Color(0xFFDEDEE3));
    });

    testWidgets(
      'name is Label Large; the class line is Body in the accent colour',
      (tester) async {
        await pump(tester);
        final name = tester.widget<Text>(find.text('Aarav Kumar')).style!;
        expect([name.fontSize, name.fontWeight], [16, FontWeight.w500]);
        final selected = tester.widget<Text>(find.text('Class 4')).style!;
        expect([selected.fontSize, selected.fontWeight], [14, FontWeight.w400]);
        expect(selected.color, const Color(0xFF3E3EA8));
        final other = tester.widget<Text>(find.text('Class 8')).style!;
        expect(other.color, const Color(0xFF6E6E7A));
      },
    );

    testWidgets('avatar 40, rows 12 apart, chips with the Figma check', (
      tester,
    ) async {
      await pump(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('profile-avatar')).first),
        const Size(40, 40),
      );
      final rows = find.byKey(const ValueKey('profile-row'));
      final a = tester.getRect(rows.at(0));
      final b = tester.getRect(rows.at(1));
      expect(b.top - a.bottom, 12);
      expect(a.left, 16);
      expect(a.width, 343);
      expect(
        tester
            .widgetList<AppIcon>(find.byType(AppIcon))
            .any((i) => i.asset == AppIcons.check),
        isTrue,
      );
    });

    testWidgets('Continue is a 343 x 56 primary button, 32 under the rows', (
      tester,
    ) async {
      await pump(tester);
      final button = find.ancestor(
        of: find.text('Continue'),
        matching: find.byType(ElevatedButton),
      );
      final size = tester.getSize(button);
      expect([size.width, size.height], [343, 56]);
      final last = tester.getRect(
        find.byKey(const ValueKey('profile-row')).at(1),
      );
      expect(tester.getTopLeft(button).dy - last.bottom, 32);
    });

    test('the sheet uses no Material icons', () {
      final text = File(
        'lib/shared/widgets/profile_switcher.dart',
      ).readAsStringSync();
      expect(RegExp(r'(?<![A-Za-z])Icons\.').hasMatch(text), isFalse);
    });
  });

  // Figma M-ME-05: "Class 4 • Science" (the category of the student's course).
  testWidgets('a row shows the class and the subject of the course', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          linkRosterProvider.overrideWith(
            (ref) async => const [
              RedeemedStudent(
                studentId: 'S1',
                name: 'Aarav Kumar',
                grade: '4',
                courseId: 'C1',
              ),
              RedeemedStudent(
                studentId: 'S2',
                name: 'Ajay Kumar',
                grade: '8',
                courseId: 'C2',
              ),
            ],
          ),
          courseVerticalByIdProvider.overrideWith(
            (ref) async => {'C1': 'science-lab', 'C2': 'financial-literacy'},
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SwitchProfileSheet(
              activeLearnerId: 'S1',
              onProfileSelected: (_) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('Financial Literacy'), findsOneWidget);
    expect(find.text('Class 4'), findsOneWidget);
    final subject = tester.widget<Text>(find.text('Science')).style!;
    expect(subject.color, const Color(0xFF3E3EA8)); // selected row: accent
    final other = tester.widget<Text>(find.text('Financial Literacy')).style!;
    expect(other.color, const Color(0xFF6E6E7A));
  });
}
