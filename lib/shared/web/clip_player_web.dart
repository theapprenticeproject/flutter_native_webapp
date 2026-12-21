import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

/// Plays a bundled audio file and returns a function that stops it. [onEnded] runs
/// when the clip ends or cannot play. A tap started it, so the browser allows it.
void Function() playClip(String assetPath, void Function() onEnded) {
  final audio = web.HTMLAudioElement()
    ..src = ui_web.assetManager.getAssetUrl(assetPath)
    ..onended = ((web.Event _) => onEnded()).toJS
    ..onerror = ((web.Event _) => onEnded()).toJS;
  audio.play().toDart.then((_) {}, onError: (_) => onEnded());
  return () => audio.pause();
}
