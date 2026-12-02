import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/providers/not_valid_text.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// The wording is the design's (C25, Feedback: fail).
/// The page after a work that is not valid. The Worker's feedback text, when it
/// has one, comes first. With none, the page said "Please send your work again"
/// AND "Please send corrected work": the same thing twice. And with no tries
/// left it said "send again" and then "you cannot send again".
final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  test('can send again, with the Worker\'s feedback: it, then the hint', () {
    expect(
      notValidText(_en, feedback: 'Too dark.', name: 'Asha'),
      'Too dark.\n\nNo worries; please send it again!',
    );
  });

  test('can send again, no feedback: one sentence only', () {
    for (final none in [null, '', '   ']) {
      expect(
        notValidText(_en, feedback: none, name: 'Asha'),
        'Hi Asha 👋\nI couldn\'t review your work 🥺 Because the photo was either '
        'a bit unclear or not of today\'s activity.\n\n'
        'No worries; please send it again!',
      );
    }
  });
}
