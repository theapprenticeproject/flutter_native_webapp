import 'dart:convert';

/// The part of the video that must be played before it counts as watched.
/// shortcut: a student can skip to the end; check the played time if that matters.
const videoDoneFraction = 0.9;

bool isVideoDone(double fraction) => fraction >= videoDoneFraction;

/// Reads the messages the YouTube iframe posts to the page. The player sends the
/// length of the video once, early, and then only the current time. So the length
/// is kept between messages.
class PlayerProgress {
  double? _length;

  /// The last played time in seconds (0 before the first message).
  double lastTime = 0;

  /// How much of the video was played (0 to 1) after this message. Null when the
  /// message has no time, or the length is not known yet.
  double? feed(Object? message) {
    if (message is! String) return null;
    try {
      final data = jsonDecode(message);
      final info = data is Map ? data['info'] : null;
      if (info is! Map) return null;
      final length = info['duration'];
      if (length is num) _length = length > 0 ? length.toDouble() : null;
      final time = info['currentTime'];
      final total = _length;
      if (time is num) lastTime = time.toDouble();
      if (time is! num || total == null) return null;
      return (time / total).clamp(0.0, 1.0);
    } on FormatException {
      return null;
    }
  }
}

/// The address of the YouTube player. [startAt] (seconds) makes it begin there.
String youtubeEmbedUrl(String youtubeId, {double startAt = 0}) =>
    'https://www.youtube.com/embed/$youtubeId'
    '?autoplay=1&playsinline=1&enablejsapi=1'
    '${startAt >= 1 ? '&start=${startAt.floor()}' : ''}';
