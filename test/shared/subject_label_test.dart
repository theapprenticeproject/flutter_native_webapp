import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';
import 'package:tapapp/shared/text/subject_label.dart';

/// The category of a course (`vrt`) as a word a child reads.
void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  test('each category has a friendly name', () {
    expect(subjectLabel(l, 'science-lab'), 'Science');
    expect(subjectLabel(l, 'arts'), 'Art');
    expect(subjectLabel(l, 'coding'), 'Coding');
    expect(subjectLabel(l, 'financial-literacy'), 'Financial Literacy');
  });

  test('no category, or an unknown one, shows nothing (never the code)', () {
    expect(subjectLabel(l, null), isNull);
    expect(subjectLabel(l, ''), isNull);
    expect(subjectLabel(l, 'xyz'), isNull);
  });
}
