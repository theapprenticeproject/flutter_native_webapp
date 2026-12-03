import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:tapapp/core/cache/cache_keys.dart';
import 'package:tapapp/core/cache/local_cache.dart';
import 'package:tapapp/core/cache/secure_token_store.dart';
import 'package:tapapp/core/network/http_client.dart';
import 'package:tapapp/domain/learner/enrollment_model.dart';
import 'package:tapapp/domain/learner/learner_state_model.dart';
import 'package:tapapp/domain/learner/learner_state_repository.dart';
import 'package:tapapp/domain/progress/progress_repository.dart';

import '../../support/fake_worker.dart';

/// The account was reset on the server (a tester, or the product team). The
/// Worker's points only go up (R-75), so a total lower than the saved one means
/// a reset. The phone then forgets what it saved for that student: before, the
/// WhatsApp browser kept showing the old course, steps and feedback.
void main() {
  late Directory dir;
  late Box<String> values;
  late Box<String> indexes;
  late LocalCache cache;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('tap_reset_');
    Hive.init(dir.path);
    values = await Hive.openBox<String>('values');
    indexes = await Hive.openBox<String>('indexes');
    cache = LocalCache.forTesting(values, indexes);
    await cache.setForeverRawList(CacheKeys.linkRoster(), [
      {
        'student_id': 'S1',
        'name': 'Asha',
        'grade': '5',
        'points': 100,
        'course_id': 'Course-A',
      },
    ]);
    // What the phone saved while the student was playing.
    await cache.setForeverRaw(
      CacheKeys.learnerState('S1'),
      LearnerStateModel(
        learnerId: 'S1',
        xp: 100,
        enrollment: EnrollmentModel(course: 'Course-A'),
      ).toJson(),
    );
    await cache.setForeverRaw(CacheKeys.activityProgress('S1'), {
      'learner_id': 'S1',
      'course': 'Course-A',
      'unit_index': 2,
      'video_done': true,
    });
    await cache.setForeverRaw(CacheKeys.feedback('S1', 'AS-1'), {
      'stage': 'valid',
    });
    await cache.setForeverRaw(CacheKeys.homeCelebration('S1'), {'seen': false});
    // Another student on the same phone must not be touched.
    await cache.setForeverRaw(CacheKeys.feedback('S2', 'AS-1'), {
      'stage': 'valid',
    });
  });

  tearDown(() async {
    await values.close();
    await indexes.close();
    await dir.delete(recursive: true);
  });

  LearnerStateRepository repoFor(FakeHandler reply) {
    final http = HttpClient(
      SecureTokenStore(const FlutterSecureStorage()),
      dio: Dio()..httpClientAdapter = FakeWorkerAdapter(reply),
    );
    return LearnerStateRepository(
      http,
      cache,
      progress: ProgressRepository(http),
      resolveCourse: (id) async => id,
    );
  }

  ({int status, Object body}) sync(Map<String, dynamic> body) =>
      ok({'updated_at': 9, ...body});

  test(
    'points lower than the saved ones: the saved data is forgotten',
    () async {
      final repo = repoFor(
        (_) => sync({
          'changed': true,
          'points': 0,
          'current_learning_unit': 'U-1',
        }),
      );
      await repo.refreshPoints('S1');

      final state = await repo.readCached('S1');
      expect(state!.xp, 0); // started again from the Worker's answer
      expect(cache.getForeverRaw(CacheKeys.activityProgress('S1')), isNull);
      expect(cache.getForeverRaw(CacheKeys.feedback('S1', 'AS-1')), isNull);
      expect(cache.getForeverRaw(CacheKeys.homeCelebration('S1')), isNull);
      // Only this student: the other one on the phone keeps theirs.
      expect(cache.getForeverRaw(CacheKeys.feedback('S2', 'AS-1')), isNotNull);
    },
  );

  test('normal points (the same or more) keep everything', () async {
    final repo = repoFor((_) => sync({'changed': true, 'points': 120}));
    await repo.refreshPoints('S1');
    expect((await repo.readCached('S1'))!.xp, 120);
    expect(cache.getForeverRaw(CacheKeys.activityProgress('S1')), isNotNull);
    expect(cache.getForeverRaw(CacheKeys.feedback('S1', 'AS-1')), isNotNull);
  });

  test('an answer with no data (changed: false) keeps everything', () async {
    final repo = repoFor((_) => sync({'changed': false}));
    await repo.refreshPoints('S1');
    expect((await repo.readCached('S1'))!.xp, 100);
    expect(cache.getForeverRaw(CacheKeys.feedback('S1', 'AS-1')), isNotNull);
  });

  test('a Worker error keeps everything (never wipe on a failure)', () async {
    final repo = repoFor((_) => failure(500, 'SERVER_ERROR', 'down'));
    await repo.refreshPoints('S1');
    expect((await repo.readCached('S1'))!.xp, 100);
    expect(cache.getForeverRaw(CacheKeys.activityProgress('S1')), isNotNull);
  });
}
