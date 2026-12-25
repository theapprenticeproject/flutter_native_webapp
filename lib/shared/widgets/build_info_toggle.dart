import 'dart:async';

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';

import '../../core/constants/build_info.dart';

/// Long-press [child], or tap it 5 times quickly, to see the build line (the
/// commit, the Flutter version and the Worker the build talks to) in a dialog. A
/// tester reads it to be sure which build a phone runs. The taps are there
/// because a long press does not always work in the WhatsApp browser.
class BuildInfoToggle extends StatefulWidget {
  const BuildInfoToggle({required this.child, super.key});

  final Widget child;

  @override
  State<BuildInfoToggle> createState() => _BuildInfoToggleState();
}

class _BuildInfoToggleState extends State<BuildInfoToggle> {
  static const _taps = 5;
  static const _window = Duration(seconds: 1);
  static const _hold = kLongPressTimeout; // the usual long press
  static const _slop = 12.0; // a finger may move this far and still be a hold

  int _count = 0;
  Timer? _reset;
  Timer? _holdTimer;
  Offset? _down;

  // Raw pointer events, not gestures: inside the page's text selection area,
  // quick taps and a long press are taken by the selection (they select words).
  // The count starts again when a tap is more than a second after the last one.
  void _onDown(PointerDownEvent e) {
    _down = e.position;
    _holdTimer?.cancel();
    _holdTimer = Timer(_hold, _show);
    _reset?.cancel();
    _reset = Timer(_window, () => _count = 0);
    if (++_count >= _taps) {
      _count = 0;
      _holdTimer?.cancel();
      _show();
    }
  }

  void _onMove(PointerMoveEvent e) {
    final start = _down;
    if (start != null && (e.position - start).distance > _slop) {
      _holdTimer?.cancel(); // it is a scroll, not a hold
    }
  }

  void _onEnd(PointerEvent _) => _holdTimer?.cancel();

  @override
  void dispose() {
    _reset?.cancel();
    _holdTimer?.cancel();
    super.dispose();
  }

  void _show() => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Build'),
      content: SelectableText(BuildInfo.label),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _onDown,
    onPointerMove: _onMove,
    onPointerUp: _onEnd,
    onPointerCancel: _onEnd,
    child: SelectionContainer.disabled(child: widget.child),
  );
}
