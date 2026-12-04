import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/gallery/gallery_models.dart';
import 'package:tapapp/features/gallery/presentation/gallery_view.dart';
import 'package:tapapp/shared/widgets/app_icon.dart';

/// R-6, R-59, R-85: the Gallery shows the student's own work, and a grid of
/// other students' valid work with initials only, a "Load more" button and a
/// viewer. With no work yet it shows a friendly empty state.
GalleryItem _item(String id, String initials, {bool video = false}) =>
    GalleryItem(
      submissionId: id,
      initials: initials,
      isVideo: video,
      url: 'https://r2.example/$id.webp',
    );

Future<void> _pump(
  WidgetTester tester, {
  String? ownWorkUrl,
  bool shared = false,
  String? ownName,
  String? grade,
  List<GalleryItem> items = const [],
  bool loading = false,
  bool failed = false,
  bool hasMore = false,
  bool loadingMore = false,
  bool moreFailed = false,
  int shareBonus = 0,
  int activityPoints = 0,
  VoidCallback? onShare,
  VoidCallback? onLoadMore,
  VoidCallback? onRetry,
  void Function(int)? onOpen,
}) async {
  tester.view.physicalSize = const Size(420, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: GalleryView(
          activityTitle: 'Build a Glowing LED Card',
          ownWorkUrl: ownWorkUrl,
          shared: shared,
          ownName: ownName,
          grade: grade,
          items: items,
          loading: loading,
          failed: failed,
          hasMore: hasMore,
          loadingMore: loadingMore,
          moreFailed: moreFailed,
          shareBonus: shareBonus,
          activityPoints: activityPoints,
          onShare: onShare ?? () {},
          onLoadMore: onLoadMore ?? () {},
          onRetry: onRetry ?? () {},
          onOpen: onOpen ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the activity title', (tester) async {
    await _pump(tester);
    expect(find.text('Build a Glowing LED Card'), findsOneWidget);
  });

  group('your submission', () {
    testWidgets('not shared: a box with a Share your work button', (
      tester,
    ) async {
      var shared = 0;
      await _pump(tester, onShare: () => shared++);
      expect(find.text('Your submission'), findsOneWidget);
      expect(find.text('Share your work'), findsOneWidget);
      await tester.tap(find.text('Share your work'));
      expect(shared, 1);
    });

    testWidgets("shared: shows the work and the \"You've shared\" tag", (
      tester,
    ) async {
      await _pump(
        tester,
        shared: true,
        ownWorkUrl: 'https://gcs.example/mine.webp',
      );
      expect(find.text("You've shared"), findsOneWidget);
      expect(find.text('Share your work'), findsNothing);
    });

    testWidgets('shared but the file link is not known: still says shared', (
      tester,
    ) async {
      await _pump(tester, shared: true);
      expect(find.text("You've shared"), findsOneWidget);
    });
  });

  group("other students' work", () {
    testWidgets('a grid with the heading and initials only', (tester) async {
      await _pump(
        tester,
        items: [_item('1', 'DS'), _item('2', 'A'), _item('3', 'MS')],
      );
      expect(find.text('From TAP students like you'), findsOneWidget);
      expect(find.text('DS'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('MS'), findsOneWidget);
    });

    testWidgets('a video tile says it is a video', (tester) async {
      await _pump(tester, items: [_item('1', 'DS', video: true)]);
      expect(find.byIcon(Icons.play_circle_fill_rounded), findsOneWidget);
    });

    testWidgets('tapping a tile opens the viewer at that work', (tester) async {
      int? opened;
      await _pump(
        tester,
        items: [_item('1', 'DS'), _item('2', 'AB')],
        onOpen: (i) => opened = i,
      );
      await tester.tap(find.text('AB'));
      expect(opened, 1);
    });

    testWidgets('no work yet: a friendly empty state', (tester) async {
      await _pump(tester);
      expect(find.textContaining('No shared work yet'), findsOneWidget);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('loading: a progress indicator, no empty text', (tester) async {
      await _pump(tester, loading: true);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('No shared work yet'), findsNothing);
    });

    testWidgets('could not load: a plain message and Try again', (
      tester,
    ) async {
      var retried = 0;
      await _pump(tester, failed: true, onRetry: () => retried++);
      expect(find.textContaining("couldn't load"), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      await tester.tap(find.text('Try again'));
      expect(retried, 1);
    });
  });

  group('Load more', () {
    testWidgets('shown when there is more, and it loads', (tester) async {
      var loads = 0;
      await _pump(
        tester,
        items: [_item('1', 'DS')],
        hasMore: true,
        onLoadMore: () => loads++,
      );
      await tester.tap(find.text('Load more'));
      expect(loads, 1);
    });

    testWidgets('hidden when there is no more', (tester) async {
      await _pump(tester, items: [_item('1', 'DS')]);
      expect(find.text('Load more'), findsNothing);
    });

    testWidgets('while loading more: a spinner, no second button', (
      tester,
    ) async {
      await _pump(
        tester,
        items: [_item('1', 'DS')],
        hasMore: true,
        loadingMore: true,
      );
      expect(find.text('Load more'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('load more failed: the work stays and the button comes back', (
      tester,
    ) async {
      await _pump(
        tester,
        items: [_item('1', 'DS')],
        hasMore: true,
        moreFailed: true,
      );
      expect(find.text('DS'), findsOneWidget);
      expect(find.textContaining("couldn't load more"), findsOneWidget);
      expect(find.text('Load more'), findsOneWidget);
    });
  });

  testWidgets('a tile shows the short name next to a 32 avatar', (
    tester,
  ) async {
    await _pump(
      tester,
      items: [
        const GalleryItem(
          submissionId: 'n',
          initials: 'PS',
          name: 'Priya S.',
          isVideo: false,
          url: 'https://r2.example/n.webp',
        ),
      ],
    );
    expect(find.text('Priya S.'), findsOneWidget);
    final circle = find.byKey(const ValueKey('initials-circle'));
    final t = tester.widget<Text>(
      find.descendant(of: circle, matching: find.text('PS')),
    );
    expect(t.style!.fontSize, 12);
    expect(
      tester.getTopLeft(find.text('Priya S.')).dx -
          tester.getTopRight(circle).dx,
      greaterThanOrEqualTo(8),
    );
  });

  testWidgets('the header shows what the whole activity can earn', (
    tester,
  ) async {
    // Not the 25 of the work alone: the video, work, review and quiz together.
    await _pump(tester, shareBonus: 25, activityPoints: 50);
    expect(find.text('+50'), findsOneWidget);
    expect(find.text('+25'), findsNothing);
    expect(find.byKey(const ValueKey('points-pill')), findsOneWidget);
    // Figma M-GA-01: the pill is under the activity name.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('points-pill'))).dy,
      greaterThan(
        tester.getBottomLeft(find.text('Build a Glowing LED Card')).dy,
      ),
    );
    await _pump(tester);
    expect(find.byKey(const ValueKey('points-pill')), findsNothing);
  });

  testWidgets('v1 has no time-left pill (R-72)', (tester) async {
    await _pump(tester, items: [_item('1', 'DS')]);
    expect(find.textContaining('Ends in'), findsNothing);
    expect(find.textContaining('left'), findsNothing);
  });

  // The R2 picture links have no CORS headers. On the web, Flutter downloads a
  // picture's bytes by default, which then fails and shows only the placeholder.
  // `fallback` uses a plain browser <img> when the download fails, which needs
  // no CORS.
  testWidgets(
    'pictures fall back to a browser image, so R2 links without CORS show',
    (tester) async {
      await _pump(
        tester,
        shared: true,
        ownWorkUrl: 'https://gcs.example/mine.webp',
        items: [_item('1', 'DS'), _item('2', 'AB')],
      );
      // The logos at the top are bundled pictures: only the works come from R2.
      final images = tester
          .widgetList<Image>(find.byType(Image))
          .where((i) => i.image is! AssetImage)
          .toList();
      expect(images.length, greaterThanOrEqualTo(3));
      for (final image in images) {
        final provider = image.image;
        expect(provider, isA<NetworkImage>());
        expect(
          (provider as NetworkImage).webHtmlElementStrategy,
          WebHtmlElementStrategy.fallback,
        );
      }
    },
  );

  // Design M-GA-01, M-GA-02 and M-GA-03.
  group('the design', () {
    testWidgets('not shared: "Your work isn\'t here yet" in a dashed box', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text("Your work isn't here yet"), findsOneWidget);
      expect(find.byKey(const ValueKey('own-work-empty')), findsOneWidget);
    });

    testWidgets('shared: your work with your name and "(You)"', (tester) async {
      await _pump(tester, shared: true, ownName: 'Aarav Kumar');
      expect(find.text('Aarav Kumar (You)'), findsOneWidget);
      expect(find.text("You've shared"), findsOneWidget);
    });

    testWidgets('the class and the kind of work, under "From TAP students"', (
      tester,
    ) async {
      await _pump(tester, grade: '4');
      expect(
        find.text('Class 4 · same activity · shared from schools across TAP'),
        findsOneWidget,
      );
    });

    testWidgets('a work is a white card with the initials in a circle', (
      tester,
    ) async {
      await _pump(tester, items: [_item('a', 'PS')]);
      expect(find.byKey(const ValueKey('work-card-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('initials-circle')), findsOneWidget);
    });

    testWidgets('the logos are at the top', (tester) async {
      await _pump(tester);
      expect(find.byKey(const ValueKey('logo-divider')), findsOneWidget);
    });
  });

  // Product bug #39: the Figma M-GA-02 sentence without the timer.
  group('the "not shared yet" sentence', () {
    testWidgets('with the points: no timer, the rest as in the Figma', (
      tester,
    ) async {
      await _pump(tester, shared: false, shareBonus: 25);
      expect(
        find.text('Share it to earn +25 points and show it to TAP students.'),
        findsOneWidget,
      );
      expect(find.textContaining('timer'), findsNothing);
    });

    testWidgets(
      'the points are the ones it is given (they come from the Worker)',
      (tester) async {
        await _pump(tester, shared: false, shareBonus: 30);
        expect(
          find.text('Share it to earn +30 points and show it to TAP students.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('without the points (not known yet): the plain sentence', (
      tester,
    ) async {
      await _pump(tester, shared: false);
      expect(
        find.text('Share your work to show it to TAP students.'),
        findsOneWidget,
      );
    });
  });

  // Figma M-GA-01 and M-GA-02 (mobile): Heading titles, a 36 high "You've
  // shared" chip, the own-work card radius 20, tiles 178 high with radius 20,
  // 16 between them, 24 between the sections, a 56 high "Load more". Product
  // bug #56 (text) and the Gallery page design.
  group('the Figma Gallery page', () {
    final works = [
      _item('a', 'PS'),
      _item('b', 'RM'),
      _item('c', 'AK'),
      _item('d', 'KT'),
    ];
    Future<void> pumpPage(WidgetTester tester, {bool shared = true}) => _pump(
      tester,
      shared: shared,
      ownName: 'Aarav Kumar',
      grade: '4',
      items: works,
      hasMore: true,
      shareBonus: 25,
    );
    TextStyle style(WidgetTester t, String text) =>
        t.widget<Text>(find.text(text)).style!;

    testWidgets('the titles are Heading 18 / 600, the sub line Caption 12', (
      tester,
    ) async {
      await pumpPage(tester);
      for (final title in ['Your submission', 'From TAP students like you']) {
        final st = style(tester, title);
        expect(
          [st.fontSize, st.fontWeight],
          [18, FontWeight.w600],
          reason: title,
        );
      }
      final sub = style(
        tester,
        'Class 4 · same activity · shared from schools across TAP',
      );
      expect([sub.fontSize, sub.fontWeight], [12, FontWeight.w400]);
      expect(sub.color, const Color(0xFF6E6E7A));
    });

    testWidgets('the top: an accent eyebrow and a Heading activity name', (
      tester,
    ) async {
      await pumpPage(tester);
      final eyebrow = style(tester, "THIS WEEK'S ACTIVITY");
      expect([eyebrow.fontSize, eyebrow.fontWeight], [12, FontWeight.w400]);
      expect(eyebrow.color, const Color(0xFF3E3EA8));
      final name = style(tester, 'Build a Glowing LED Card');
      expect([name.fontSize, name.fontWeight], [18, FontWeight.w600]);
    });

    testWidgets(
      'the "You\'ve shared" chip: 36 high, green, with the Figma icon',
      (tester) async {
        await pumpPage(tester);
        final chip = find.byKey(const ValueKey('shared-chip'));
        expect(tester.getSize(chip).height, 36);
        final d = tester.widget<Container>(chip).decoration! as BoxDecoration;
        expect(d.color, const Color(0xFFE4F5EA));
        final label = style(tester, "You've shared");
        expect([label.fontSize, label.fontWeight], [14, FontWeight.w500]);
        expect(label.color, const Color(0xFF1F7A49));
        expect(
          tester
              .widgetList<AppIcon>(
                find.descendant(of: chip, matching: find.byType(AppIcon)),
              )
              .single
              .asset,
          AppIcons.successSolid,
        );
      },
    );

    testWidgets('the own work card: light purple, purple border, radius 20', (
      tester,
    ) async {
      await pumpPage(tester);
      final card = find.byKey(const ValueKey('own-work-card'));
      final d = tester.widget<Container>(card).decoration! as BoxDecoration;
      expect(d.color, const Color(0xFFE8E8FB));
      expect(d.borderRadius, BorderRadius.circular(20));
      expect((d.border! as Border).top.color, const Color(0xFF5B5BD6));
      final image = find.byKey(const ValueKey('own-work-image'));
      expect(tester.getSize(image).height, 200);
      final name = style(tester, 'Aarav Kumar (You)');
      expect([name.fontSize, name.fontWeight], [14, FontWeight.w500]);
    });

    testWidgets('the tiles: 178 high, radius 20, 16 apart, picture 120', (
      tester,
    ) async {
      await pumpPage(tester);
      final tiles = [
        for (final id in ['a', 'b', 'c'])
          tester.getRect(find.byKey(ValueKey('work-card-$id'))),
      ];
      expect(tiles.every((r) => r.height == 178), isTrue);
      expect(tiles[1].left - tiles[0].right, 16); // across
      expect(tiles[2].top - tiles[0].bottom, 16); // down
      final d =
          tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byKey(const ValueKey('work-card-a')),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(d.borderRadius, BorderRadius.circular(20));
      expect(
        tester.getSize(find.byKey(const ValueKey('tile-image-a'))).height,
        120,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('initials-circle')).first),
        const Size(32, 32),
      );
    });

    testWidgets('the sections are 24 apart', (tester) async {
      await pumpPage(tester);
      final own = tester.getRect(find.byKey(const ValueKey('own-work-card')));
      final next = tester.getRect(find.text('From TAP students like you'));
      expect(next.top - own.bottom, 24);
    });

    testWidgets('"Load more" is 56 high', (tester) async {
      await pumpPage(tester);
      expect(tester.getSize(find.byType(FilledButton)).height, 56);
    });

    testWidgets('not shared yet: Label title, Caption sentence, a 56 button', (
      tester,
    ) async {
      await pumpPage(tester, shared: false);
      final title = style(tester, "Your work isn't here yet");
      expect([title.fontSize, title.fontWeight], [14, FontWeight.w500]);
      final sentence = style(
        tester,
        'Share it to earn +25 points and show it to TAP students.',
      );
      expect([sentence.fontSize, sentence.fontWeight], [12, FontWeight.w400]);
      expect(tester.getSize(find.byType(ElevatedButton)).height, 56);
      expect(
        tester
            .widgetList<AppIcon>(find.byType(AppIcon))
            .any((i) => i.asset == AppIcons.info),
        isTrue,
      );
    });
  });
}
