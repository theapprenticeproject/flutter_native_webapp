import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/domain/learning_progress/activity_models.dart';
import 'package:tapapp/domain/program_content/course_detail_model.dart';
import 'package:tapapp/core/media/youtube_thumbnail.dart';

/// Product bug #35: the Home card picture is the unit's video picture from YouTube.
CourseUnitModel _unit(List<CourseVideoModel> videos) => CourseUnitModel(
  name: 'Unit',
  description: '',
  requiredComponents: '',
  difficulty: '',
  xp: 0,
  videos: videos,
  assignments: const [],
);

CourseDetailModel _course(CourseUnitModel unit) => CourseDetailModel(
  id: 'C1',
  name: 'Course',
  level: '',
  vertical: '',
  kitLess: false,
  description: '',
  units: [unit],
);

void main() {
  test('the thumbnail is the first video\'s YouTube picture', () {
    final unit = CourseUnit.fromCourse(
      _course(
        _unit(const [
          CourseVideoModel(
            id: 1,
            name: 'v',
            description: '',
            youtubeId: 'abc123',
            points: 10,
          ),
        ]),
      ),
      0,
    );
    expect(unit.thumbnailUrl, youtubeThumbnailUrl('abc123'));
  });

  test('a unit with no video has no thumbnail', () {
    final unit = CourseUnit.fromCourse(_course(_unit(const [])), 0);
    expect(unit.thumbnailUrl, '');
  });
}
