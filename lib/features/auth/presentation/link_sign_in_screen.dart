import '../../../l10n/l10n.dart';
import '../../../shared/web/address_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../domain/auth/auth_provider.dart';
import '../../../domain/learning_progress/activity_models.dart';
import '../../../domain/learning_progress/home_dashboard_provider.dart';
import '../../../domain/profile/profile_provider.dart';
import '../../../shared/errors/friendly_error.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';

/// Opens the WhatsApp magic link (`/l/<code>`). It swaps the code for the
/// student tokens, then shows the name picker if the phone has several
/// children, or goes on to Home if it has one (R-32, R-34).
class LinkSignInScreen extends ConsumerStatefulWidget {
  const LinkSignInScreen({required this.code, this.studentId, super.key});

  final String code;

  /// The child the link names (`?st_id=`, the feedback-ready message). Null for
  /// an ordinary login link.
  final String? studentId;

  @override
  ConsumerState<LinkSignInScreen> createState() => _LinkSignInScreenState();
}

class _LinkSignInScreenState extends ConsumerState<LinkSignInScreen> {
  Object? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    if (_error != null) setState(() => _error = null);
    try {
      final repository = await ref.read(magicLinkRepositoryProvider.future);
      final result = await repository.redeem(
        widget.code,
        studentId: widget.studentId,
      );
      ref.invalidate(activeProfileProvider);
      clearPathFromAddressBar();
      if (!mounted) return;
      // st_id only counts when that child has feedback waiting. If a link names a
      // child by mistake, siblings still get the picker, as before.
      final atFeedback = result.chosen && await _atFeedback();
      if (!mounted) return;
      if (atFeedback) {
        context.go(AppRoutes.classroom);
      } else if (result.students.length > 1) {
        context.go(AppRoutes.profileSelect);
      } else {
        context.go(AppRoutes.home);
      }
    } catch (e) {
      debugPrint('Opening the link failed: $e');
      if (mounted) setState(() => _error = e);
    }
  }

  /// The link named a child (the feedback-ready message). True if that child's
  /// activity is at the feedback stage (valid, or a work to send again): the
  /// classroom has the Results chat. False otherwise, or if the stage cannot be
  /// read: an old message used again must not land on the wrong page.
  Future<bool> _atFeedback() async {
    final keep = ref.listenManual(learningDashboardProvider, (_, _) {});
    try {
      final dashboard = await ref.read(learningDashboardProvider.future);
      return dashboard.stage == LearningStage.feedbackReady;
    } catch (e) {
      debugPrint('Could not read the stage for the link: $e');
      return false;
    } finally {
      keep.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error == null) {
      return Scaffold(body: LoadingView(message: context.l10n.linkOpening));
    }

    // A bad or old link cannot be fixed by trying again.
    final friendly = describeError(error, context.l10n);
    if (friendly.action == ErrorAction.signInAgain) {
      return ErrorView(
        title: context.l10n.linkNotWorkingTitle,
        message: context.l10n.linkNotWorkingMessage,
        buttonText: '',
        onRetry: _noop,
        showButton: false,
      );
    }

    return ErrorView(
      title: friendly.title,
      message: friendly.message,
      buttonText: friendly.buttonText,
      onRetry: _open,
    );
  }
}

void _noop() {}
