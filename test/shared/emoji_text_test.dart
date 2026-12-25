import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/text/emoji_text.dart';

/// PM (watch4.png): in the browser the camcorder 📹 and the coin 🪙 came out as
/// small grey scribbles, because the emoji font on the phone has no picture for
/// them. The Figma shows Apple's pictures, so these two are drawn from images
/// exported from the Figma (`assets/emoji/`). Every other emoji stays as text.
void main() {
  const style = TextStyle(fontSize: 16, height: 24 / 16);
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('a text with no picture emoji is a plain Text', (tester) async {
    await tester.pumpWidget(app(const EmojiText('Hello 👇👇👇', style: style)));
    expect(find.byType(Image), findsNothing);
    expect(tester.widget<Text>(find.text('Hello 👇👇👇')).style, style);
  });

  testWidgets('the camcorder and the coin are the Figma pictures', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const EmojiText('below📹 and earn *10 points*🪙 now', style: style)),
    );
    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    final assets = [for (final i in images) (i.image as AssetImage).assetName];
    expect(assets, ['assets/emoji/1f4f9.png', 'assets/emoji/1fa99.png']);
    for (final i in images) {
      expect([i.width, i.height], [18.4, 18.4], reason: '1.15 x the text');
    }
  });

  testWidgets('the words around them stay, in order', (tester) async {
    await tester.pumpWidget(
      app(const EmojiText('below📹 and earn 10 points🪙 now', style: style)),
    );
    final rich = tester.widget<RichText>(find.byType(RichText).first);
    expect(
      rich.text.toPlainText(includePlaceholders: false),
      'below and earn 10 points now',
    );
  });

  testWidgets('a screen reader reads the whole text, emoji included', (
    tester,
  ) async {
    const text = 'earn 10 points🪙';
    await tester.pumpWidget(app(const EmojiText(text, style: style)));
    expect(tester.widget<Text>(find.byType(Text)).semanticsLabel, text);
  });

  // Product team, 8 Dec: words between *stars* are bold (WhatsApp style). The
  // stars themselves are not shown.
  group('*bold* words', () {
    List<InlineSpan> spans(WidgetTester t) {
      final all = <InlineSpan>[];
      t.widget<RichText>(find.byType(RichText).first).text.visitChildren((s) {
        all.add(s);
        return true;
      });
      return all;
    }

    testWidgets('the words between stars are bold, the stars are gone', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const EmojiText('earn *10 points* now', style: style)),
      );
      final rich = tester.widget<RichText>(find.byType(RichText).first);
      expect(rich.text.toPlainText(), 'earn 10 points now');
      final bold = [
        for (final s in spans(tester))
          if (s is TextSpan && s.style?.fontWeight == FontWeight.w700) s.text,
      ];
      expect(bold, ['10 points']);
    });

    testWidgets('bold and the coin picture work together', (tester) async {
      await tester.pumpWidget(
        app(const EmojiText('*Oh no!*💔 earn *10 points*🪙', style: style)),
      );
      expect(find.byType(Image), findsOneWidget);
      final rich = tester.widget<RichText>(find.byType(RichText).first);
      expect(
        rich.text.toPlainText(includePlaceholders: false),
        'Oh no!💔 earn 10 points',
      );
    });

    testWidgets('a screen reader does not hear the stars', (tester) async {
      await tester.pumpWidget(
        app(const EmojiText('earn *10 points*🪙', style: style)),
      );
      expect(
        tester.widget<Text>(find.byType(Text)).semanticsLabel,
        'earn 10 points🪙',
      );
    });

    testWidgets('a single star stays as it is', (tester) async {
      await tester.pumpWidget(app(const EmojiText('5 * 3 = 15', style: style)));
      expect(find.text('5 * 3 = 15'), findsOneWidget);
    });
  });

  test('the two pictures exist, are PNG files and are sharp enough', () {
    for (final name in ['1f4f9', '1fa99']) {
      final bytes = File('assets/emoji/$name.png').readAsBytesSync();
      expect(bytes.sublist(1, 4), 'PNG'.codeUnits, reason: name);
      expect(bytes.length, greaterThan(1500), reason: '$name is not empty');
    }
    expect(File('pubspec.yaml').readAsStringSync(), contains('assets/emoji/'));
  });
}
