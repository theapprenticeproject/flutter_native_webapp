import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'youtube_progress.dart';

/// The YouTube iframe. It starts at once (it is built after the student tapped
/// the video) and reports how much was played, through the player's own
/// messages (`enablejsapi`), so no YouTube script is loaded.
Widget buildYoutubeEmbed(
  String youtubeId, {
  required ValueChanged<double> onProgress,
}) => _YoutubeEmbed(youtubeId: youtubeId, onProgress: onProgress);

int _embeds = 0;

class _YoutubeEmbed extends StatefulWidget {
  const _YoutubeEmbed({required this.youtubeId, required this.onProgress});

  final String youtubeId;
  final ValueChanged<double> onProgress;

  @override
  State<_YoutubeEmbed> createState() => _YoutubeEmbedState();
}

class _YoutubeEmbedState extends State<_YoutubeEmbed> {
  final _viewType = 'youtube-iframe-${_embeds++}';
  StreamSubscription<web.MessageEvent>? _messages;
  final _progress = PlayerProgress();

  int _loads = 0;

  /// The next load is the one we asked for (a reload at the right second).
  bool _resumeLoad = false;

  @override
  void initState() {
    super.initState();
    final iframe = web.HTMLIFrameElement()
      ..src = youtubeEmbedUrl(widget.youtubeId)
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allow =
          'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture'
      ..allowFullscreen = true;
    iframe.addEventListener(
      'load',
      (web.Event _) {
        // A second load means the browser reloaded the iframe (it does this when
        // the page moves it, for example when a new message appears). The player
        // would start again at 0, so load it again at the second it was at.
        if (++_loads > 1) {
          if (_resumeLoad) {
            _resumeLoad = false;
          } else if (_progress.lastTime >= 1) {
            _resumeLoad = true;
            iframe.src = youtubeEmbedUrl(
              widget.youtubeId,
              startAt: _progress.lastTime,
            );
            return;
          }
        }
        // Without this message the player sends no time.
        iframe.contentWindow?.postMessage(
          '{"event":"listening","id":1,"channel":"widget"}'.toJS,
          '*'.toJS,
        );
      }.toJS,
    );
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (_) => iframe);
    _messages = web.EventStreamProviders.messageEvent
        .forTarget(web.window)
        .listen((event) {
          final data = event.data;
          final fraction = _progress.feed(
            data.isA<JSString>() ? (data as JSString).toDart : null,
          );
          if (fraction != null) widget.onProgress(fraction);
        });
  }

  @override
  void dispose() {
    _messages?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
