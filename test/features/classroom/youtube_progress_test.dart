import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/youtube_progress.dart';

/// The YouTube iframe posts JSON text to the page: the length once, early, and
/// then the current time again and again. The class counts the video as watched
/// when 90% of it was reached (product feedback 2026-12).
String _info(Map<String, num> info) =>
    '{"event":"infoDelivery","info":${_json(info)}}';
String _json(Map<String, num> m) =>
    '{${m.entries.map((e) => '"${e.key}":${e.value}').join(',')}}';

void main() {
  test('the length comes once, the time later', () {
    final p = PlayerProgress();
    expect(p.feed(_info({'duration': 600})), isNull); // no time yet
    expect(p.feed(_info({'currentTime': 300})), 0.5);
    expect(p.feed(_info({'currentTime': 540})), 0.9);
  });

  test('time and length in one message work too', () {
    expect(
      PlayerProgress().feed(_info({'currentTime': 30, 'duration': 60})),
      0.5,
    );
  });

  test('messages with no time, or no length yet, give nothing', () {
    final p = PlayerProgress();
    expect(p.feed('{"event":"onReady"}'), isNull);
    expect(p.feed(_info({'volume': 50})), isNull);
    expect(p.feed(_info({'currentTime': 10})), isNull); // length not known
    expect(p.feed(_info({'duration': 0, 'currentTime': 10})), isNull);
    expect(p.feed('not json'), isNull);
    expect(p.feed(null), isNull);
    expect(p.feed(42), isNull);
  });

  test('a time past the end is cut to 1', () {
    expect(
      PlayerProgress().feed(_info({'currentTime': 700, 'duration': 600})),
      1.0,
    );
  });

  test('watched from 90%', () {
    expect(isVideoDone(0.89), isFalse);
    expect(isVideoDone(0.9), isTrue);
    expect(isVideoDone(1), isTrue);
  });

  // Edge can reload the iframe when the page moves it (a new message under the
  // video). The player then starts at 0, so the page seeks back.
  test('the last played time is kept, in seconds', () {
    final p = PlayerProgress();
    expect(p.lastTime, 0);
    p.feed(_info({'duration': 600, 'currentTime': 12.5}));
    expect(p.lastTime, 12.5);
    p.feed(_info({'currentTime': 540}));
    expect(p.lastTime, 540);
    p.feed('{"event":"onReady"}'); // no time: the last one stays
    expect(p.lastTime, 540);
  });

  // After a reload the iframe gets `start=` in its address, so it begins where
  // the student was (the player cannot always be told to seek in time).
  test('the embed address starts at 0 by default', () {
    expect(
      youtubeEmbedUrl('abc123'),
      'https://www.youtube.com/embed/abc123?autoplay=1&playsinline=1&enablejsapi=1',
    );
  });

  test('the embed address can start later, in whole seconds', () {
    expect(
      youtubeEmbedUrl('abc123', startAt: 540.9),
      'https://www.youtube.com/embed/abc123?autoplay=1&playsinline=1&enablejsapi=1&start=540',
    );
    expect(youtubeEmbedUrl('abc123', startAt: 0.4), isNot(contains('start=')));
  });
}
