import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/providers/quiz_end_art.dart';

/// The quiz end has two tiers (product team, 8 Dec): 0 to 2 right, "You gave your
/// best", no celebration picture; more than 2 right, "You are very smart" with
/// the WOW CHAMP picture (design C22).
void main() {
  test('3 or more right: a good score, the WOW CHAMP picture', () {
    for (final c in [3, 4, 5]) {
      expect(isGoodQuizScore(correct: c, total: 5), isTrue, reason: '$c of 5');
      expect(
        quizEndArt(correct: c, total: 5),
        'assets/class-screen/won-champ.png',
      );
    }
  });

  test('0 to 2 right: not a good score, no picture', () {
    for (final c in [0, 1, 2]) {
      expect(isGoodQuizScore(correct: c, total: 5), isFalse, reason: '$c of 5');
      expect(quizEndArt(correct: c, total: 5), isNull);
    }
  });

  test('a short quiz with every answer right is a good score', () {
    expect(isGoodQuizScore(correct: 2, total: 2), isTrue);
    expect(isGoodQuizScore(correct: 1, total: 2), isFalse);
  });

  test('a quiz with no questions is not a good score', () {
    expect(isGoodQuizScore(correct: 0, total: 0), isFalse);
    expect(quizEndArt(correct: 0, total: 0), isNull);
  });
}
