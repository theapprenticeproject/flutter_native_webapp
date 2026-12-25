import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/core/theme/app_theme.dart';

/// Figma: every bottom sheet (Ask TAP, the picture, a project) is white. Material 3
/// tints a sheet with the seed colour (lavender) unless the theme says otherwise
/// (product bugs #7, #15 and #16).
void main() {
  test('bottom sheets are white, with no tint', () {
    final t = AppTheme.themeData.bottomSheetTheme;
    expect(t.backgroundColor, Colors.white);
    expect(t.surfaceTintColor, Colors.transparent);
  });

  testWidgets('a modal sheet really is white', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => const SizedBox(height: 100, child: Text('sheet')),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final material = tester.widget<Material>(
      find
          .ancestor(of: find.text('sheet'), matching: find.byType(Material))
          .first,
    );
    expect(material.color, Colors.white);
    expect(material.surfaceTintColor, Colors.transparent);
  });
}
