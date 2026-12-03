import 'dart:async';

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

  int _count = 0;
  Timer? _reset;

  // The count starts again when a tap is more than a second after the last one.
  void _tap() {
    _reset?.cancel();
    _reset = Timer(_window, () => _count = 0);
    if (++_count >= _taps) {
      _count = 0;
      _show();
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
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
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _tap,
    onLongPress: _show,
    // The logo is not selectable text: the long press must open the dialog.
    child: SelectionContainer.disabled(child: widget.child),
  );
}
