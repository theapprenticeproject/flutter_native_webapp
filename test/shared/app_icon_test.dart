import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/app_header.dart'
    show ActivityPointsCoin, PointsCoin;
import 'package:tapapp/shared/widgets/app_icon.dart';

/// The icons are the Figma icon library (24px grid, 2px stroke), exported as SVG
/// and tinted by the screen, so one file serves any colour.
void main() {
  testWidgets('an icon has the size and the colour it is given', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: AppIcon(AppIcons.home, size: 20, color: Colors.white),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SvgPicture)), const Size(20, 20));
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      picture.colorFilter,
      const ColorFilter.mode(Colors.white, BlendMode.srcIn),
    );
  });

  test('every icon file exists and has no editor background', () {
    for (final asset in AppIcons.all) {
      final file = File(asset);
      expect(file.existsSync(), isTrue, reason: asset);
      final svg = file.readAsStringSync();
      expect(svg, contains('viewBox="0 0 24 24"'), reason: asset);
      // Figma's export has a light grey square behind the icon.
      expect(
        svg.contains('#F5F5F5'),
        isFalse,
        reason: '$asset has a background',
      );
    }
  });

  test('each subject category has its own Figma icon', () {
    expect(AppIcons.forSubject('science-lab'), AppIcons.science);
    expect(AppIcons.forSubject('arts'), AppIcons.visualArts);
    expect(AppIcons.forSubject('coding'), AppIcons.coding);
    expect(AppIcons.forSubject('financial-literacy'), AppIcons.finLit);
    expect(AppIcons.forSubject(null), AppIcons.book); // not known: generic
    expect(AppIcons.forSubject('xyz'), AppIcons.book);
  });

  // Figma "icon/gamification-points", Style=Color: a golden coin with a white star.
  // It has its own colours, so it is not drawn through [AppIcon] (one colour).
  // Product bug #6: use it everywhere for points.
  test('the points coin is the Figma colour icon', () {
    final svg = File(AppIcons.pointsCoin).readAsStringSync();
    expect(svg, contains('#E8A13B')); // the gold
    expect(svg, contains('fill="white"')); // the star
  });

  testWidgets('both points coins show the Figma coin', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [PointsCoin(size: 24), ActivityPointsCoin(size: 18)],
        ),
      ),
    );
    final svgs = tester
        .widgetList<SvgPicture>(find.byType(SvgPicture))
        .toList();
    expect(svgs, hasLength(2));
    for (final svg in svgs) {
      expect(
        (svg.bytesLoader as SvgAssetLoader).assetName,
        AppIcons.pointsCoin,
      );
      expect(svg.colorFilter, isNull, reason: 'the coin keeps its own colours');
    }
    expect(
      tester.getSize(find.byKey(const ValueKey('points-coin'))),
      const Size(24, 24),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('activity-points-coin'))),
      const Size(18, 18),
    );
  });
}
