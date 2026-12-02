import 'package:flutter/material.dart';
import '../../core/theme/app_text.dart';

/// The secondary button of the Figma ("Secondary Button/mobile-48"): light purple
/// with a dark purple label, for a second choice such as "I'll do it later →"
/// (design S-01). 48 high, radius 12, Label Large (16 / 24, medium). An optional
/// arrow or icon after the label.
class AppTonalButton extends StatelessWidget {
  const AppTonalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailing,
    this.height = 48,
    this.minWidth = 0,
    this.radius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailing;

  /// 48 high by default. The "Ask TAP" button of the header is 48 by 96 (Figma).
  final double height;
  final double minWidth;

  /// 12 by default (Figma radius-md).
  final double radius;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFE8E8FB),
        foregroundColor: const Color(0xFF3E3EA8),
        minimumSize: Size(minWidth, height),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelLarge(color: const Color(0xFF3E3EA8)),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 6),
            Icon(trailing, size: 18),
          ],
        ],
      ),
    );
  }
}
