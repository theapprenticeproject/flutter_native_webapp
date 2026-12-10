import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:tapapp/core/cache/local_cache.dart';
import 'package:tapapp/domain/welcome/welcome_seen.dart';

/// Product team (8 Dec, issue 12): the "Welcome back" screen shows only the
/// first time. After that the student goes straight Home.
void main() {
  late Directory dir;
  late Box<String> values;
  late Box<String> indexes;
  late LocalCache cache;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tap_welcome_');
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

  test('a student who never saw it: not seen', () {
    expect(welcomeSeen(cache, 'S1'), isFalse);
  });

  test('after Continue it is seen, and only for that student', () async {
    await markWelcomeSeen(cache, 'S1');
    expect(welcomeSeen(cache, 'S1'), isTrue);
    expect(
      welcomeSeen(cache, 'S2'),
      isFalse,
      reason: 'another child, same phone',
    );
  });
}
