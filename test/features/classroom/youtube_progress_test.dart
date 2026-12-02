import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/youtube_progress.dart';

/// The YouTube iframe posts JSON text to the page. The class counts the video
/// as watched when 90% of it was reached (product feedback 2026-12).
String _info(num current, num duration) =>
    '{"event":"infoDelivery","info":{"currentTime":$current,"duration":$duration}}';

void main() {
  test('the played part of the video, from the iframe message', () {
    expect(playerFraction(_info(300, 600)), 0.5);
    expect(playerFraction(_info(540, 600)), 0.9);
  });

  test('messages with no time or no length give nothing', () {
    expect(playerFraction('{"event":"onReady"}'), isNull);
    expect(
      playerFraction('{"event":"infoDelivery","info":{"volume":50}}'),
      isNull,
    );
    expect(playerFraction(_info(10, 0)), isNull);
    expect(playerFraction('not json'), isNull);
    expect(playerFraction(null), isNull);
    expect(playerFraction(42), isNull);
  });

  test('a time past the end is cut to 1', () {
    expect(playerFraction(_info(700, 600)), 1.0);
  });

  test('watched from 90%', () {
    expect(isVideoDone(0.89), isFalse);
    expect(isVideoDone(0.9), isTrue);
    expect(isVideoDone(1), isTrue);
  });
}
