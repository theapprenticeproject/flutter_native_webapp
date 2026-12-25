import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/program_content/course_detail_model.dart';
import 'package:tapapp/domain/program_content/course_index_entry_model.dart';
import 'package:tapapp/domain/program_content/course_vertical.dart';

/// `vrt` in the course files is the category. One course ("Coding with
/// OctoStudio (TapApp)") has "003" where the others say "coding". We read it as
/// coding until the content is fixed.
void main() {
  test('003 is coding, the real categories stay as they are', () {
    expect(normalizeVertical('003'), 'coding');
    for (final v in knownVerticals) {
      expect(normalizeVertical(v), v);
    }
    expect(normalizeVertical(''), '');
  });

  test('the course index and the course file both read it', () {
    final index = CourseIndexEntryModel.fromJson({'id': 'c', 'vrt': '003'});
    expect(index.vertical, 'coding');
    final detail = CourseDetailModel.fromJson({'id': 'c', 'vrt': '003'});
    expect(detail.vertical, 'coding');
  });

  test('every bundled course has a known category (after the 003 fix)', () {
    for (final lang in ['en', 'hi', 'kn', 'mr', 'pa']) {
      final raw = File(
        'assets/data/courses/$lang/index.json',
      ).readAsStringSync();
      final courses = CourseIndexEntryModel.listFromJson(
        (jsonDecode(raw) as Map)['courses'],
      );
      for (final c in courses) {
        expect(knownVerticals, contains(c.vertical), reason: '$lang ${c.id}');
      }
    }
  });
}
