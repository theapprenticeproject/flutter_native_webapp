import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import 'card_deck_wrapper.dart';

/// The one Home card of the design (Figma M-F2-01, "Activity card"): a thumbnail,
/// the title, a chip, and a primary button. Every Home state uses it, so the
/// start, the quiz, the send-project and the waiting cards look the same (QA:
/// "buttons and UI colours are inconsistent and do not match the design").
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.title,
    required this.buttonLabel,
    required this.onPressed,
    this.thumbnailUrl,
    this.chip,
    this.body,
  });

  final String title;
  final String buttonLabel;
  final VoidCallback? onPressed;

  /// The activity's picture: the video's picture from YouTube (product bug #35).
  /// Without one, or if it does not load, a grey tile.
  final String? thumbnailUrl;

  /// What is going on (an [ActivityChip]), under the title.
  final Widget? chip;

  /// A line of explanation under the chip (for example while waiting).
  final String? body;

  @override
  Widget build(BuildContext context) {
    // Figma "Activity card": padding 16 and gap 16. The card is as high as its
    // content, with no empty space above the button.
    return CardDeckWrapper(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const ValueKey('activity-thumb'),
              height: 176,
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEF1),
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: thumbnailUrl == null || thumbnailUrl!.isEmpty
                  ? const _Placeholder()
                  : Image.network(
                      thumbnailUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _Placeholder(),
                    ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.title()),
                  if (chip != null) ...[const SizedBox(height: 12), chip!],
                  if (body != null) ...[
                    const SizedBox(height: 12),
                    Text(body!, style: AppText.bodyLarge()),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: buttonLabel,
              onPressed: onPressed,
              tall: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(Icons.image_outlined, color: Color(0xFFB9BBC8), size: 30),
  );
}

/// The chip of the design (Figma "Chips/gamification-points"): a light orange
/// pill with an orange icon and dark orange text.
class ActivityChip extends StatelessWidget {
  const ActivityChip({super.key, required this.text, this.icon, this.leading});

  /// An icon, or a [leading] widget (for example the points coin) instead.
  final IconData? icon;
  final Widget? leading;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('activity-chip'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFCEFD6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading ?? Icon(icon, size: 16, color: const Color(0xFFE8A13B)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF9A5B00),
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
