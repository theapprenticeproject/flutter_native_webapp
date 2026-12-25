import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The designer's note: we used the same heavy bold everywhere. Figma has four
/// weights: Title 700, Heading 600, Label 500, and regular 400 for the rest. No
/// screen sets a heavier weight than the Title's.
void main() {
  test('no text is heavier than 700', () {
    final heavy = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.contains('/l10n/gen/')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (RegExp(r'FontWeight\.w[89]00').hasMatch(lines[i])) {
          heavy.add('${file.path}:${i + 1}');
        }
      }
    }
    expect(heavy, isEmpty, reason: 'use AppText (Title 700, Heading 600, ...)');
  });
}
