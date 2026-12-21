import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../web/clip_player.dart';

/// `assets/audio/index.json`: app text key -> language -> clip (documentation/audio.md).
final audioIndexProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final text = await rootBundle.loadString('assets/audio/index.json');
  return jsonDecode(text) as Map<String, dynamic>;
});

/// The asset path of the clip for [key] in [lang], or null. No clip means no
/// speaker icon, and the app never plays another language (R-55).
String? clipPathFor(Map<String, dynamic>? index, String key, String lang) {
  final hash = (index?[key] as Map<String, dynamic>?)?[lang]?['hash'];
  return hash == null ? null : 'assets/audio/$lang/$hash.mp3';
}

/// Starts a clip and returns its stop function. Tests replace it.
final clipEngineProvider =
    Provider<void Function() Function(String, void Function())>(
      (ref) => playClip,
    );

/// The clip that is playing now (its asset path), or null. One clip plays at a
/// time: a tap on another icon stops the first. A tap on the same icon stops it,
/// and a tap after that plays it again.
class ClipPlayer extends AutoDisposeNotifier<String?> {
  void Function()? _stop;

  @override
  String? build() {
    ref.onDispose(() => _stop?.call()); // leaving the screen stops the sound
    return null;
  }

  void toggle(String path) {
    final wasPlaying = state == path;
    _stop?.call();
    _stop = null;
    state = null;
    if (wasPlaying) return;
    state = path;
    _stop = ref.read(clipEngineProvider)(path, () {
      if (state == path) {
        _stop = null;
        state = null;
      }
    });
  }
}

final clipPlayerProvider = NotifierProvider.autoDispose<ClipPlayer, String?>(
  ClipPlayer.new,
);
