import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../domain/gallery/gallery_provider.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/media/open_in_new_tab.dart';
import '../../../../shared/widgets/gallery_viewer.dart';

/// "See what friends made 👀" and three tiles (design M-S-01 and M-S-04). The
/// emoji are part of the design, not placeholders. A tap opens the work of other
/// students (R-85): the label opens the first, a tile opens its own.
class FriendsMadeRow extends StatelessWidget {
  const FriendsMadeRow({super.key, required this.onOpen});

  /// The place of the work to open, 0 for the label.
  final ValueChanged<int> onOpen;

  static const _emoji = ['🐱', '🚀', '🌈'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onOpen(0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              context.l10n.classSeeFriends,
              style: AppText.caption(color: AppTheme.subheadingColor),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < _emoji.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  key: ValueKey('friend-tile-$i'),
                  onTap: () => onOpen(i),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Text(
                      _emoji[i],
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// [FriendsMadeRow] with the real work of other students. A tap opens the same
/// overlay page as the Gallery (product team, 7 Dec), over the activity. With no
/// work to show yet, it opens the Gallery page.
class ClassFriendsMade extends ConsumerWidget {
  const ClassFriendsMade({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(galleryProvider).items;
    return FriendsMadeRow(
      onOpen: (i) {
        if (items.isEmpty) {
          context.go(AppRoutes.gallery);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GalleryViewer(
              items: items,
              initialIndex: i,
              // The student is on the page where the work is sent.
              canShare: false,
              onShare: () {},
              onOpenVideo: openInNewTab,
            ),
          ),
        );
      },
    );
  }
}
