import 'dart:convert';

/// The part of the video that must be played before it counts as watched.
/// shortcut: a student can skip to the end; check the played time if that matters.
const videoDoneFraction = 0.9;

bool isVideoDone(double fraction) => fraction >= videoDoneFraction;

/// How much of the video was played (0 to 1), from a message the YouTube iframe
/// posted to the page. Null when the message has no time or no length.
double? playerFraction(Object? message) {
  if (message is! String) return null;
  try {
    final data = jsonDecode(message);
    final info = data is Map ? data['info'] : null;
    if (info is! Map) return null;
    final time = info['currentTime'];
    final length = info['duration'];
    if (time is! num || length is! num || length <= 0) return null;
    return (time / length).clamp(0.0, 1.0);
  } on FormatException {
    return null;
  }
}
