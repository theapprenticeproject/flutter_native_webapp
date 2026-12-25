import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:tapapp/core/cache/cache_keys.dart';
import 'package:tapapp/core/cache/local_cache.dart';
import 'package:tapapp/core/cache/secure_token_store.dart';
import 'package:tapapp/core/network/http_client.dart';
import 'package:tapapp/domain/learner/enrollment_model.dart';
import 'package:tapapp/domain/learner/learner_state_model.dart';
import 'package:tapapp/domain/learner/learner_state_provider.dart';
import 'package:tapapp/domain/learner/learner_state_repository.dart';
import 'package:tapapp/domain/progress/progress_repository.dart';

import '../../support/fake_worker.dart';

/// A sibling showed 39 points in WhatsApp after the account was reset to 0.
/// (1) A changed course restarted the student from the old login list and never
/// asked the Worker for the points. (2) A Worker answer later than the 3 second
/// wait was saved, but the screen kept the old number.
class _Gated extends FakeWorkerAdapter {
  _Gated(super.handler);

  final gate = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await gate.future;
    return super.fetch(options, requestStream, cancelFuture);
  }
}

void main() {
  late Directory dir;
  late Box<String> values;
  late Box<String> indexes;
  late LocalCache cache;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('tap_sibling_');
    Hive.init(dir.path);
    values = await Hive.openBox<String>('values');
    indexes = await Hive.openBox<String>('indexes');
    cache = LocalCache.forTesting(values, indexes);
  });

  tearDown(() async {
    await values.close();
    await indexes.close();
    await dir.delete(recursive: true);
  });

  ProviderContainer container(FakeWorkerAdapter worker, {Duration? wait}) {
    final http = HttpClient(
      SecureTokenStore(const FlutterSecureStorage()),
      dio: Dio()..httpClientAdapter = worker,
    );
    final repo = LearnerStateRepository(
      http,
      cache,
      progress: ProgressRepository(http),
      resolveCourse: (id) async => id,
    );
    final c = ProviderContainer(
      overrides: [
        learnerStateRepositoryProvider.overrideWith((ref) async => repo),
        if (wait != null) syncWaitProvider.overrideWithValue(wait),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> save({required String course, required int xp}) async {
    await cache.setForeverRawList(CacheKeys.linkRoster(), [
      {
        'student_id': 'S2',
        'name': 'Sibling',
        'grade': '5',
        'points': 39, // the old login list
        'course_id': 'Course-A',
      },
    ]);
    await cache.setForeverRaw(
      CacheKeys.learnerState('S2'),
      LearnerStateModel(
        learnerId: 'S2',
        xp: xp,
        enrollment: EnrollmentModel(course: course),
      ).toJson(),
    );
  }

  ({int status, Object body}) zero(FakeRequest _) =>
      ok({'changed': true, 'updated_at': 9, 'points': 0});

  test('a changed course still asks the Worker for the points', () async {
    await save(
      course: 'Course-OLD',
      xp: 39,
    ); // the login list now says Course-A
    final worker = FakeWorkerAdapter(zero);
    final state = await container(
      worker,
    ).read(learnerStateDataProvider('S2').future);
    expect(worker.seen.map((r) => r.path), contains('/progress/sync'));
    expect(state.xp, 0, reason: 'the Worker\'s points, not the old login list');
  });

  test('a Worker answer after the wait is shown when it arrives', () async {
    await save(course: 'Course-A', xp: 39);
    final worker = _Gated(zero);
    final c = container(worker, wait: const Duration(milliseconds: 50));
    final sub = c.listen(learnerStateDataProvider('S2'), (_, _) {});
    addTearDown(sub.close);

    final first = await c.read(learnerStateDataProvider('S2').future);
    expect(first.xp, 39, reason: 'the saved points, the Worker is still slow');

    worker.gate.complete(); // the Worker answers late
    var xp = first.xp;
    for (var i = 0; i < 40 && xp != 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      xp = (await c.read(learnerStateDataProvider('S2').future)).xp ?? -1;
    }
    expect(xp, 0);
    expect(
      worker.seen.where((r) => r.path == '/progress/sync'),
      hasLength(1),
      reason: 'it shows the late answer, it does not ask again',
    );
  });
}
