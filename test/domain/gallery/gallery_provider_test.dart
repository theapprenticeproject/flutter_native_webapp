import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/gallery/gallery_header_provider.dart';
import 'package:tapapp/domain/gallery/gallery_models.dart';
import 'package:tapapp/domain/gallery/gallery_provider.dart';
import 'package:tapapp/domain/gallery/gallery_repository.dart';

/// Product team: the Gallery shows work of the activity the student is on, as an
/// example of what to make.
class _Repo implements GalleryRepository {
  final asked = <String?>[];

  @override
  Future<GalleryPage> page({String? cursor, String? assignmentId}) async {
    asked.add(assignmentId);
    return const GalleryPage(items: [], cursor: null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<List<String?>> _run(Future<String?> Function() assignment) async {
  final repo = _Repo();
  final container = ProviderContainer(
    overrides: [
      galleryRepositoryProvider.overrideWithValue(repo),
      currentAssignmentIdProvider.overrideWith((ref) => assignment()),
    ],
  );
  addTearDown(container.dispose);
  container.listen(galleryProvider, (_, _) {});
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return repo.asked;
}

void main() {
  test('the Gallery asks for the work of the current assignment', () async {
    expect(await _run(() async => 'AS-3'), ['AS-3']);
  });

  test('no assignment found: any valid work, as before', () async {
    expect(await _run(() async => null), [null]);
  });

  test('the assignment cannot be read: any valid work, as before', () async {
    expect(await _run(() async => throw StateError('no course')), [null]);
  });
}
