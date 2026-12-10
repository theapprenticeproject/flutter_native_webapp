import 'package:flutter/material.dart';

/// Emoji that are drawn from pictures taken from the Figma. In the browser the
/// phone's emoji font has no good picture for these two (they came out as small
/// grey scribbles), and the Figma shows Apple's. Every other emoji is left as
/// text, where it looks right.
// shortcut: two pictures, 40 px (sharp up to about 20 px on a 2x screen). Add
// more emoji here when one looks wrong: export it from the Figma as a PNG into
// `assets/emoji/` named by its code point.
const _emojiPictures = {
  '📹': 'assets/emoji/1f4f9.png',
  '🪙': 'assets/emoji/1fa99.png',
};

/// Words between stars are bold, like in WhatsApp: `earn *10 points*`.
final _bold = RegExp(r'\*([^*\n]+)\*');

/// A [Text] that draws the emoji of [_emojiPictures] as pictures, a little bigger
/// than the letters (1.15 x), like an emoji in a font. Words between `*stars*`
/// are bold and the stars are not shown (product team, 8 Dec).
class EmojiText extends StatelessWidget {
  const EmojiText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final plain = text.replaceAllMapped(_bold, (m) => m[1]!);
    if (plain == text && !_emojiPictures.keys.any(text.contains)) {
      return Text(text, style: style);
    }
    final size = (style.fontSize ?? 14) * 1.15;
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _bold.allMatches(text)) {
      _addSpans(spans, text.substring(last, m.start), size, bold: false);
      _addSpans(spans, m[1]!, size, bold: true);
      last = m.end;
    }
    _addSpans(spans, text.substring(last), size, bold: false);
    // The reader says the real text, emoji included, without the stars.
    return Text.rich(
      TextSpan(style: style, children: spans),
      semanticsLabel: plain,
    );
  }

  static void _addSpans(
    List<InlineSpan> spans,
    String part,
    double size, {
    required bool bold,
  }) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.w700) : null;
    var word = StringBuffer();
    void flush() {
      if (word.isNotEmpty) {
        spans.add(TextSpan(text: word.toString(), style: style));
      }
      word = StringBuffer();
    }

    for (final rune in part.runes) {
      final ch = String.fromCharCode(rune);
      final picture = _emojiPictures[ch];
      if (picture == null) {
        word.write(ch);
        continue;
      }
      flush();
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Image.asset(
            picture,
            width: size,
            height: size,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      );
    }
    flush();
  }
}
