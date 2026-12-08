import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/http_client_provider.dart';
import 'gallery_header_provider.dart';
import 'gallery_notifier.dart';
import 'gallery_repository.dart';

final galleryRepositoryProvider = Provider<GalleryRepository>(
  (ref) => GalleryRepository(ref.watch(httpClientProvider)),
);

/// The Gallery grid. It loads the first page when the tab opens.
final galleryProvider =
    StateNotifierProvider.autoDispose<GalleryNotifier, GalleryState>((ref) {
      final notifier = GalleryNotifier(ref.watch(galleryRepositoryProvider));
      // The work of the activity the student is on, as an example of what to
      // make. shortcut: if the activity cannot be found, any valid work is shown
      // (the old behaviour) instead of an empty Gallery.
      var disposed = false;
      ref.onDispose(() => disposed = true);
      ref
          .read(currentAssignmentIdProvider.future)
          .then<void>(
            (id) => disposed ? null : notifier.load(assignmentId: id),
            onError: (_) => disposed ? null : notifier.load(),
          );
      return notifier;
    });
