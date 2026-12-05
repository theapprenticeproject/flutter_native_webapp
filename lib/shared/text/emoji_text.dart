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

/// A [Text] that draws the emoji of [_emojiPictures] as pictures, a little bigger
/// than the letters (1.15 x), like an emoji in a font.
class EmojiText extends StatelessWidget {
  const EmojiText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (!_emojiPictures.keys.any(text.contains)) {
      return Text(text, style: style);
    }
    final size = (style.fontSize ?? 14) * 1.15;
    final spans = <InlineSpan>[];
    var word = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final picture = _emojiPictures[ch];
      if (picture == null) {
        word.write(ch);
        continue;
      }
      if (word.isNotEmpty) spans.add(TextSpan(text: word.toString()));
      word = StringBuffer();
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
    if (word.isNotEmpty) spans.add(TextSpan(text: word.toString()));
    // The reader says the real text, emoji included.
    return Text.rich(
      TextSpan(style: style, children: spans),
      semanticsLabel: text,
    );
  }
}
