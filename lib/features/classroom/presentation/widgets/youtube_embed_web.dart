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

  /// Where to go back to when the iframe was reloaded (null when it was not).
  double? _resumeAt;
  JSObject? _frame;
  int _loads = 0;

  @override
  void initState() {
    super.initState();
    final iframe = web.HTMLIFrameElement()
      ..src =
          'https://www.youtube.com/embed/${widget.youtubeId}?autoplay=1&playsinline=1&enablejsapi=1'
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allow =
          'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture'
      ..allowFullscreen = true;
    // Without this message the player sends no time.
    _frame = iframe;
    iframe.addEventListener(
      'load',
      (web.Event _) {
        // A second load means the browser reloaded the iframe (Edge does this
        // when the page moves it). It would start again at 0: remember where
        // the student was, and seek there when the player talks again.
        if (++_loads > 1 && _progress.lastTime > 1) {
          _resumeAt = _progress.lastTime;
        }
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
          final text = data.isA<JSString>() ? (data as JSString).toDart : null;
          final before = _progress.lastTime;
          final fraction = _progress.feed(text);
          final resume = _resumeAt;
          if (resume != null && _progress.lastTime != before) {
            // The player is running again: go back, once.
            _resumeAt = null;
            (_frame as web.HTMLIFrameElement).contentWindow?.postMessage(
              youtubeSeekCommand(resume).toJS,
              '*'.toJS,
            );
          }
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
