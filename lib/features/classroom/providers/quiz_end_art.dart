/// A good quiz score: more than 2 answers right (product team, 8 Dec), or every
/// answer right in a quiz of 2 or fewer questions.
// shortcut: the limit of 2 is fixed, not a share of the questions. If quizzes get
// longer, use a share (for example 60%).
bool isGoodQuizScore({required int correct, required int total}) =>
    total > 0 && (correct > 2 || correct == total);

/// The picture after the quiz. The design (C22) shows "WOW CHAMP" for a good
/// score. A low score gets no picture, only the kind words of TAP Buddy.
String? quizEndArt({required int correct, required int total}) =>
    isGoodQuizScore(correct: correct, total: total)
    ? 'assets/class-screen/won-champ.png'
    : null;
