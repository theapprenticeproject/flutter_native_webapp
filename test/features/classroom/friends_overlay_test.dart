import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tapapp/core/router/app_routes.dart';
import 'package:tapapp/domain/gallery/gallery_models.dart';
import 'package:tapapp/l10n/l10n.dart';
import 'package:tapapp/domain/gallery/gallery_notifier.dart';
import 'package:tapapp/domain/gallery/gallery_provider.dart';
import 'package:tapapp/domain/gallery/gallery_repository.dart';
import 'package:tapapp/features/classroom/presentation/widgets/friends_made_row.dart';
import 'package:tapapp/shared/widgets/gallery_viewer.dart';

/// Product team (7 Dec, row 3): the work of other students opens in the same
/// overlay page as in the Gallery, not on the Gallery page.
class _Repo implements GalleryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Notifier extends GalleryNotifier {
  _Notifier(List<GalleryItem> items) : super(_Repo()) {
    state = GalleryState(items: items, loading: false);
  }
}

final _see = lookupAppLocalizations(const Locale('en')).classSeeFriends;

String _pos(int n, int total) =>
    lookupAppLocalizations(const Locale('en')).galleryPosition(n, total);

GalleryItem _item(String id) => GalleryItem(
  submissionId: id,
  initials: id.toUpperCase(),
  isVideo: false,
  url: 'https://r2.example/$id.webp',
);

Future<void> _pump(WidgetTester tester, List<GalleryItem> items) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: ClassFriendsMade()),
      ),
      GoRoute(
        path: AppRoutes.gallery,
        builder: (_, _) => const Text('GALLERY PAGE'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [galleryProvider.overrideWith((ref) => _Notifier(items))],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('a tile opens the overlay at its own work', (tester) async {
    await _pump(tester, [_item('a'), _item('b'), _item('c')]);
    await tester.tap(find.text('🚀'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryViewer), findsOneWidget);
    expect(find.text(_pos(2, 3)), findsOneWidget);
    expect(find.text('GALLERY PAGE'), findsNothing);
  });

  testWidgets('the label opens the first work', (tester) async {
    await _pump(tester, [_item('a'), _item('b')]);
    await tester.tap(find.text(_see));
    await tester.pumpAndSettle();
    expect(find.text(_pos(1, 2)), findsOneWidget);
  });

  testWidgets('the close button goes back to the activity', (tester) async {
    await _pump(tester, [_item('a'), _item('b')]);
    await tester.tap(find.text('🐱'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('viewer-close')));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryViewer), findsNothing);
    expect(find.text(_see), findsOneWidget);
  });

  testWidgets('no work to show yet: the Gallery page opens as before', (
    tester,
  ) async {
    await _pump(tester, const []);
    await tester.tap(find.text('🚀'));
    await tester.pumpAndSettle();
    expect(find.text('GALLERY PAGE'), findsOneWidget);
  });
}
