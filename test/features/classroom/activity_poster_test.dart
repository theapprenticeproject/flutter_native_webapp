import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/l10n/l10n.dart';
import 'package:tapapp/features/classroom/presentation/widgets/activity_poster.dart';

/// Tracker #48: the product team's "How to submit Activity?" poster is the
/// default picture of a submission ask (English, and Hindi for Hindi students).
void main() {
  test('Hindi students get the Hindi poster, everyone else English', () {
    expect(
      activityPosterAsset('hi'),
      'assets/class-screen/activity_poster_hi.webp',
    );
    for (final code in ['en', 'kn', 'mr', 'pa', '']) {
      expect(
        activityPosterAsset(code),
        'assets/class-screen/activity_poster_en.webp',
      );
    }
  });

  test('both poster files are in the app', () {
    for (final code in ['en', 'hi']) {
      expect(File(activityPosterAsset(code)).existsSync(), isTrue);
    }
  });

  testWidgets('ActivityPoster shows the picture for the app language', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('hi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ActivityPoster()),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, activityPosterAsset('hi'));
    expect(image.fit, BoxFit.contain);
  });
}
