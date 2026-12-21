import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../audio/clip_audio.dart';

/// The speaker icon on a TAP Buddy bubble (Figma M-C03 and others). It shows only
/// when there is a clip for [audioKey] in the app language. A tap plays the clip,
/// and a tap while it plays stops it.
class SpeakerButton extends ConsumerWidget {
  const SpeakerButton({super.key, required this.audioKey});

  final String audioKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final index = ref.watch(audioIndexProvider).valueOrNull;
    final path = clipPathFor(index, audioKey, lang);
    if (path == null) return const SizedBox.shrink();
    final playing = ref.watch(clipPlayerProvider) == path;
    final l = context.l10n;
    return Semantics(
      button: true,
      label: playing ? l.audioStop : l.audioPlay,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ref.read(clipPlayerProvider.notifier).toggle(path),
        // 20 across as in the Figma, with a larger area to tap.
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            playing ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
            size: 20,
            color: AppTheme.buttonColor,
          ),
        ),
      ),
    );
  }
}
