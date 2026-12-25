import 'package:flutter/material.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/text/emoji_text.dart';

/// The bubble above the video (design M-C03): "Watch the video by clicking on the
/// link below… and earn 10 points". It looks like every TAP Buddy bubble (Figma
/// "Message Bubble/mobile", the same as `ClassTextBubble`): 300 wide, radius 20,
/// padding 16 and 12, Body Large text. The text wraps inside the bubble. It used
/// to sit in a Row with no width limit, so on a narrow phone it was cut off.
class ClassVideoPrompt extends StatelessWidget {
  const ClassVideoPrompt({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.classroomMessageSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: EmojiText(text, style: AppText.bodyLarge()),
        ),
      ),
    );
  }
}
