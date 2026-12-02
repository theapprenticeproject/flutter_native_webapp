import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../../l10n/l10n.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import 'class_video_prompt.dart';
import 'youtube_progress.dart';
import '../../../../core/media/youtube_thumbnail.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/class_chat_message_model.dart';
import '../../providers/class_chat_controller.dart';
// The real YouTube iframe in a browser. The empty stub is only for platforms
// with no browser. (`dart.library.html` is the old condition, and it is false
// for newer web builds.)
import 'youtube_embed_stub.dart'
    if (dart.library.js_interop) 'youtube_embed_web.dart';

class ClassVideoCard extends StatefulWidget {
  const ClassVideoCard({
    required this.message,
    required this.controller,
    super.key,
  });

  final ClassChatMessage message;
  final ClassChatController controller;

  @override
  State<ClassVideoCard> createState() => _ClassVideoCardState();
}

class _ClassVideoCardState extends State<ClassVideoCard> {
  YoutubePlayerController? _ytController;
  String? _initializedForYoutubeId;

  /// The student tapped the video and it plays. On the web it counts as watched
  /// when 90% was played (the iframe reports the time). Elsewhere the tap counts.
  late bool _started = widget.message.data['watched'] == true;
  Timer? _noProgress;
  bool _gotProgress = false;

  void _start() {
    setState(() => _started = true);
    if (!kIsWeb) {
      widget.controller.markVideoWatched();
      return;
    }
    // shortcut: if the player never reports the time (blocked in some in-app
    // browsers), the video counts as watched after 10 seconds of playing. Make
    // it stricter once we know which browsers send nothing.
    _noProgress = Timer(const Duration(seconds: 10), () {
      if (!_gotProgress) widget.controller.markVideoWatched();
    });
  }

  void _onProgress(double fraction) {
    _gotProgress = true;
    if (isVideoDone(fraction)) widget.controller.markVideoWatched();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _noProgress?.cancel();
    _ytController?.dispose();
    super.dispose();
  }

  void _ensureController(String youtubeId) {
    if (_initializedForYoutubeId == youtubeId && _ytController != null) return;
    _ytController?.dispose();
    _ytController = YoutubePlayerController(
      initialVideoId: youtubeId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        enableCaption: false,
        forceHD: false,
      ),
    )..cue(youtubeId);
    _initializedForYoutubeId = youtubeId;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.message.data['title'] as String? ?? '';
    final youtubeId = widget.message.data['youtubeId'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClassVideoPrompt(text: context.l10n.classWatchVideo),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.classroomMessageSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.classroomMessageSurface),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: youtubeId.isEmpty
                    ? const _EmptyVideoPlaceholder()
                    : !_started
                    ? _VideoCover(youtubeId: youtubeId, onTap: _start)
                    : kIsWeb
                    ? _WebYoutubePlayer(
                        youtubeId: youtubeId,
                        onProgress: _onProgress,
                      )
                    : AspectRatio(
                        aspectRatio: 16 / 9,
                        child: _nativePlayer(youtubeId) == null
                            ? Container(color: AppTheme.classroomMessageSurface)
                            : YoutubePlayer(
                                key: ValueKey('yt_$youtubeId'),
                                controller: _ytController!,
                                showVideoProgressIndicator: true,
                                progressIndicatorColor: AppTheme.buttonColor,
                              ),
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.classWatchTitle(title),
                // Figma Body: 14, regular.
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  YoutubePlayerController? _nativePlayer(String youtubeId) {
    _ensureController(youtubeId);
    return _ytController;
  }
}

/// The video before the first tap: YouTube's own picture with a play button. A
/// tap starts the video. If the picture does not load, a plain box.
class _VideoCover extends StatelessWidget {
  const _VideoCover({required this.youtubeId, required this.onTap});

  final String youtubeId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('video-cover'),
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              youtubeThumbnailUrl(youtubeId),
              key: const Key('video-thumb'),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: AppTheme.classroomMessageSurface),
            ),
            const Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 40,
                  color: AppTheme.buttonColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyVideoPlaceholder extends StatelessWidget {
  const _EmptyVideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: AppTheme.classroomMessageSurface,
        child: const Center(
          child: Icon(
            Icons.play_arrow_rounded,
            size: 72,
            color: AppTheme.buttonColor,
          ),
        ),
      ),
    );
  }
}

class _WebYoutubePlayer extends StatelessWidget {
  const _WebYoutubePlayer({required this.youtubeId, required this.onProgress});

  final String youtubeId;
  final ValueChanged<double> onProgress;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: AppTheme.classroomMessageSurface,
        child: buildYoutubeEmbed(youtubeId, onProgress: onProgress),
      ),
    );
  }
}
