import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/l10n/gen/app_localizations.dart';

/// The words of the Figma mocks: M-C01 (start), M-C03 (watch) and M-C22 (quiz
/// end). The 10 points in the Watch text are written in the text, on purpose
/// (decided with the product team).
final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  test('start (M-C01)', () {
    expect(
      _en.chatTodayPlay('ScratchJr'),
      "Today we're going to play with ScratchJr!\n"
      'Watch a short video, then make your own project.',
    );
  });

  test('watch (M-C03)', () {
    expect(
      _en.classWatchVideo,
      'Watch the video by clicking on the link below📹 and earn *10 points*🪙\n\n'
      'Click here 👇👇👇',
    );
  });

  test('quiz end (M-C22)', () {
    expect(
      _en.chatQuizEnd('Aarav', 4, 5, 5),
      'You are very smart Aarav!🤩\n'
      'You answered 4/5 questions correctly🥳 and earned 5 points 🪙 in total!😱💃\n\n'
      'Amazing champ!🙂',
    );
  });

  test('quiz end, 0 to 2 right (product team, 8 Dec)', () {
    expect(
      _en.chatQuizEndLow('Aarav', 2, 5, 2),
      'You gave your best Aarav!🙂\n'
      'You answered 2/5 questions correctly and earned 2 points 🪙 in total!😱💃\n\n'
      'I know you will do better next time 🤩',
    );
  });

  // Figma M-C03 and M-C05 end the points with the coin 🪙 (U+1FA99). The app had
  // the disco ball 🪩 (U+1FAA9), which looks different and is missing on older
  // phones.
  test('the points emoji is the coin of the Figma, not the disco ball', () {
    expect(_en.classWatchVideo, contains('🪙'));
    expect(_en.chatVideoReward('Aarav', 10), contains('10 points🪙'));
    for (final f in Directory('lib/l10n').listSync()) {
      if (f is File && f.path.endsWith('.arb')) {
        expect(f.readAsStringSync(), isNot(contains('🪩')), reason: f.path);
      }
    }
  });
}
