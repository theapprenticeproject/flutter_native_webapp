import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/core/media/youtube_thumbnail.dart';

/// The cover of a video is the picture YouTube has for it (product bug #35). The
/// class video and the Home card both use it.
void main() {
  test('the picture of a YouTube video', () {
    expect(
      youtubeThumbnailUrl('jEE56n55OkQ'),
      'https://img.youtube.com/vi/jEE56n55OkQ/hqdefault.jpg',
    );
  });
}
