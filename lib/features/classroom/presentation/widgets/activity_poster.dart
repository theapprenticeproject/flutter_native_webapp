import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

/// The poster "How to submit Activity?" from the product team (tracker #48).
/// shortcut: only English and Hindi exist; other languages show the English one,
/// until the product team shares more.
String activityPosterAsset(String languageCode) =>
    'assets/class-screen/activity_poster_${languageCode == 'hi' ? 'hi' : 'en'}.webp';

/// The default picture of a submission ask. The box has the poster's yellow, so
/// the square poster sits in a wide box without a visible edge.
class ActivityPoster extends StatelessWidget {
  const ActivityPoster({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF8EA21),
      child: Image.asset(
        activityPosterAsset(context.l10n.localeName),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
