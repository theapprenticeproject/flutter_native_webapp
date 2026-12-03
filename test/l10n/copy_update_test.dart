import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The product team's new English copy (TAP_Buddy_Copy_Comparison.xlsx, sheet
/// "Updated Copy", 2026-12). Each row is the text of the sheet, with the sample
/// name and numbers written as placeholders.
void main() {
  final en =
      jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;

  const expected = <String, String>{
    'profileWelcome': 'Hi Champ! I am TAP Buddy', // #1
    'profilePickPrompt': 'Who is learning with me today?', // #2
    'profileContinueAs': 'Continue as {name}', // #4
    'navMe': 'Profile', // #8, #10, #75, #86
    'classTodaysActivity': 'Today’s activity 📣 📣 📣', // #33 + comment
    'classSeeFriends': 'See what your friends made 👀', // #36
    'classFriendsSaid': 'See what your friends wrote 👀', // #37
    'classAddMyWork': 'Add your work 📷', // #39, #40
    'classPhotoNeeded': 'Upload a photo (JPG or PNG)', // #41
    'classRightPhoto': 'Photo added', // #49
    'classNotAPhoto':
        'Oh no champ! 😞 This is not a photo. Try another one 🫰', // #50
    'askTapHello': 'Hello {name}!\nHow may I help you?', // #53
    'askTapBack': 'Back to activity', // #56
    'classWatchVideo':
        'Watch the video 📹 below to earn 10 points 🪙👇👇👇', // #57
    'chatVideoReward':
        'Wow! That’s amazing {name} 🤩, you just earned {points} points🪙 for '
        'watching the video 🥳🥳🥳\n\nNow it’s time to make your project 🌟', // #58
    'chatSubmitWork': 'Submit Work', // #59 (the button after the video reward)
    'classTodaysPicture': 'Today’s puzzle', // #60
    'classSpeaking': 'Speaking...', // #62
    'chatTodayPlay':
        'Today we will build with {unit}!\n'
        'Watch a short video, then make your own project.', // #64
    'chatWatchButton': 'Watch Video', // #65 (the step bar keeps "Watch")
    'classStepWatch': 'Watch',
    'chatQuizEnd':
        'Great job, {name}! 🤩 You got {correct} out of {total} right and '
        'earned {points} points 🪙. Keep going, champ! 💃💃💃', // #67
    'chatResultsAsk':
        'Great job {name}!\n'
        'Do you want to know the total points you collected so far?', // #69
    'buttonRetry': 'Try Again', // #71
    'classOfflineTitle': 'Hi {name}!\nThe app is not working right now.', // #72
    'classOfflineHint':
        'Looks like your internet is off. Tap the button below to try again.',
    'galleryFromStudentsSub':
        'Class {grade} · Shared from schools across TAP', // #77
    'meWelcome': 'Welcome, {name} 👋', // #79
    'meSubtitle': "Here's how you're doing this year", // #80
    'mePointsHelp':
        'Earn points by completing TAP Activities every week!', // #81
    'meHalfway':
        'Halfway there! Finish {n} more projects to complete TAP activities 💪', // #82
    'meProjectsHint': 'Tap a project to see your work and feedback 👇', // #83
    'meMyLevel': 'Level', // #84
    'meSkillsTitle': "You're getting better at", // #85
    'meMorePoints': 'You need {n} more points for {name}', // #87
    'meProjectsTitle': 'Projects this year', // #89
  };

  expected.forEach((key, text) {
    test(key, () => expect(en[key], text));
  });

  test('the Halfway line no longer has a year', () {
    expect(en['@meHalfway']['placeholders'].keys, ['n']);
  });

  test('the switch sheet keeps its own prompt (Figma M-ME-05)', () {
    expect(
      en['profileSwitchPrompt'],
      'Hi Champ, please select who I will talk to',
    );
  });
}
