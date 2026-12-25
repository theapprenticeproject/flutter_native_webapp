import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/gallery/gallery_models.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_tonal_button.dart';
import '../../../shared/widgets/dashed_upload_box.dart';

/// The body of the Gallery tab (R-6; design M-GA-01 and M-GA-02): the logos and
/// the current activity, the student's own work, and a grid of other students'
/// valid work with the short name (R-59, tracker 11), "Load more" and a way into the
/// viewer. It takes plain data so it is easy to test. There is no time-left
/// pill in v1 (R-72), and the "+25" pill of the design waits for the points
/// of the activity.
/// Figma text-secondary and text-accent.
const _secondary = Color(0xFF6E6E7A);
const _accent = Color(0xFF3E3EA8);

class GalleryView extends StatelessWidget {
  const GalleryView({
    required this.activityTitle,
    required this.ownWorkUrl,
    required this.shared,
    required this.items,
    required this.loading,
    required this.failed,
    required this.hasMore,
    required this.loadingMore,
    required this.moreFailed,
    required this.onShare,
    required this.onLoadMore,
    required this.onRetry,
    required this.onOpen,
    this.shareBonus = 0,
    this.activityPoints = 0,
    this.ownName,
    this.grade,
    super.key,
  });

  final String? activityTitle;

  /// A link to the student's own work, when it is known.
  final String? ownWorkUrl;
  final bool shared;

  /// The student's own name and class (for "Aarav Kumar (You)" and the line
  /// under "From TAP students like you").
  final String? ownName;
  final String? grade;
  final List<GalleryItem> items;
  final bool loading;
  final bool failed;
  final bool hasMore;
  final bool loadingMore;
  final bool moreFailed;
  final VoidCallback onShare;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;
  final void Function(int index) onOpen;

  /// The points the Worker gives for the first work of an activity. 0: not known.
  final int shareBonus;

  /// What the whole activity can earn (video, work, review, quiz). 0: not known.
  final int activityPoints;

  @override
  Widget build(BuildContext context) {
    final grade = this.grade?.trim() ?? '';
    return Column(
      children: [
        _Top(activityTitle: activityTitle, points: activityPoints),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Row(
                children: [
                  Expanded(child: _Title(context.l10n.galleryYourSubmission)),
                  if (shared) const _SharedChip(),
                ],
              ),
              const SizedBox(height: 12),
              _OwnWork(
                url: ownWorkUrl,
                shared: shared,
                name: ownName,
                shareBonus: shareBonus,
                onShare: onShare,
              ),
              const SizedBox(height: 24),
              _Title(context.l10n.galleryFromStudents),
              if (grade.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  context.l10n.galleryFromStudentsSub(grade),
                  style: AppText.caption(color: _secondary),
                ),
              ],
              const SizedBox(height: 12),
              ..._grid(context),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _grid(BuildContext context) {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 30),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (failed) {
      return [
        _Message(context.l10n.galleryLoadFailed),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onRetry,
          child: Text(context.l10n.buttonTryAgain),
        ),
      ];
    }
    if (items.isEmpty) {
      // shortcut: the curriculum team's example works (R-58) are not bundled
      // yet. Show them here when that content exists.
      return [_Message(context.l10n.galleryEmpty)];
    }
    return [
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 178,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) =>
            _Tile(item: items[i], onTap: () => onOpen(i)),
      ),
      const SizedBox(height: 16),
      if (moreFailed) ...[
        _Message(context.l10n.galleryLoadMoreFailed),
        const SizedBox(height: 8),
      ],
      if (loadingMore)
        const Center(child: CircularProgressIndicator())
      else if (hasMore)
        AppTonalButton(
          label: context.l10n.galleryLoadMore,
          onPressed: onLoadMore,
          height: 56,
        ),
    ];
  }
}

/// The white top of the page: the logos, "THIS WEEK'S ACTIVITY" and its name.
class _Top extends StatelessWidget {
  const _Top({required this.activityTitle, required this.points});

  final String? activityTitle;

  /// The points of this activity; 0 hides the pill.
  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PostOnboardingBrand(),
          if (activityTitle != null) ...[
            const SizedBox(height: 14),
            Text(
              context.l10n.galleryThisActivity,
              style: AppText.caption(color: _accent),
            ),
            const SizedBox(height: 2),
            Text(activityTitle!, style: AppText.heading()),
            // Figma M-GA-01: under the name, what this activity can give; no
            // countdown in v1 (R-72).
            if (points > 0) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: MetricPill(label: '+$points', activity: true),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.heading());
}

/// Figma "Shared Confirmation": a 36 high green pill with the success icon.
class _SharedChip extends StatelessWidget {
  const _SharedChip();

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('shared-chip'),
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFE4F5EA),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppIcon(
          AppIcons.successSolid,
          size: 20,
          color: AppTheme.successGreen,
        ),
        const SizedBox(width: 6),
        Text(
          context.l10n.galleryYouShared,
          style: AppText.label(color: const Color(0xFF1F7A49)),
        ),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.cardBackground,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.borderColor),
    ),
    child: Text(text, style: AppText.body(color: _secondary)),
  );
}

/// The round badge with the initials of a student (Figma "Avatar/mobile", 32).
class InitialsCircle extends StatelessWidget {
  const InitialsCircle(
    this.initials, {
    this.color = const Color(0xFFE8E8FB),
    super.key,
  });

  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('initials-circle'),
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Text(initials, style: AppText.caption(color: _accent)),
  );
}

class _OwnWork extends StatelessWidget {
  const _OwnWork({
    required this.url,
    required this.shared,
    required this.name,
    required this.shareBonus,
    required this.onShare,
  });

  final String? url;
  final bool shared;
  final String? name;
  final int shareBonus;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    if (!shared) {
      // Design M-GA-02: a dashed box that says the work is not here yet.
      return DashedUploadBox(
        key: const ValueKey('own-work-empty'),
        child: Column(
          children: [
            const AppIcon(AppIcons.info, size: 24),
            const SizedBox(height: 8),
            Text(context.l10n.galleryNotHere, style: AppText.label()),
            const SizedBox(height: 4),
            Text(
              shareBonus > 0
                  ? context.l10n.galleryNotHerePoints(shareBonus)
                  : context.l10n.galleryNotHereBody,
              textAlign: TextAlign.center,
              style: AppText.caption(color: _secondary),
            ),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: context.l10n.galleryShareWork,
              onPressed: onShare,
              tall: true,
            ),
          ],
        ),
      );
    }
    final who = (name ?? '').trim();
    // Figma "Gallery Card/mobile": light purple with a purple border, radius 20,
    // padding 8, a 200 high picture (radius 14) and the student row.
    return Container(
      key: const ValueKey('own-work-card'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8E8FB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.buttonColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            key: const ValueKey('own-work-image'),
            height: 200,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEF1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: url != null
                ? Image.network(
                    url!,
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _ImagePlaceholder(),
                  )
                : const _ImagePlaceholder(),
          ),
          if (who.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                InitialsCircle(initialsOf(who), color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.galleryYouSuffix(who),
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The picture box before the picture is there (Figma: the image icon).
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => const Center(
    child: AppIcon(AppIcons.image, size: 24, color: Color(0xFF9A9AA6)),
  );
}

/// Figma "Submission" tile: 178 high, radius 20, a 1 px border, padding 8, a 120
/// high picture (radius 14) and a 32 avatar.
class _Tile extends StatelessWidget {
  const _Tile({required this.item, required this.onTap});

  final GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: item.isVideo
          ? context.l10n.galleryVideoBy(item.initials)
          : context.l10n.galleryWorkBy(item.initials),
      button: true,
      child: InkWell(
        key: ValueKey('work-card-${item.submissionId}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  key: ValueKey('tile-image-${item.submissionId}'),
                  width: double.infinity,
                  height: 120,
                  child: ColoredBox(
                    color: const Color(0xFFEEEEF1),
                    child: item.isVideo
                        ? const Center(
                            child: Icon(
                              Icons.play_circle_fill_rounded,
                              size: 44,
                              color: AppTheme.buttonColor,
                            ),
                          )
                        : Image.network(
                            item.url,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const _ImagePlaceholder(),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  InitialsCircle(item.initials),
                  if (item.name.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.label(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
