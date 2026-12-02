import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import 'ask_tap_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../models/activity_step.dart';
import '../models/class_chat_message_model.dart';
import '../providers/class_chat_controller.dart';
import '../providers/class_chat_provider.dart';
import '../../../domain/learning_progress/class_session_bootstrap_provider.dart';
import '../../../domain/learning_progress/home_dashboard_provider.dart';
import '../../../domain/learner/learner_state_provider.dart';
import '../../../domain/profile/profile_provider.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_nav.dart';
import '../../../shared/widgets/load_error_view.dart';
import 'widgets/activity_step_bar.dart';
import 'widgets/chat_scroll.dart';
import 'widgets/class_chat_row.dart';
import 'widgets/class_loading_skeleton.dart';
import 'widgets/class_message_content.dart';
import 'widgets/class_reveal_widgets.dart';
import '../../../domain/learning_progress/picture_pieces.dart';
import '../../../domain/progress/app_config_provider.dart';
import 'widgets/picture_badge.dart';

class ClassScreen extends ConsumerStatefulWidget {
  const ClassScreen({super.key});

  @override
  ConsumerState<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends ConsumerState<ClassScreen> {
  int _attempt = 0;

  Future<void> _startNextActivity() async {
    final profile = await ref.read(activeProfileProvider.future);
    if (profile == null) return;
    final repository = await ref.read(learnerStateRepositoryProvider.future);
    await repository.clearHomeCelebration(profile.learnerId);
    ref.invalidate(learningDashboardProvider);
    ref.invalidate(classSessionBootstrapProvider);
    if (!mounted) return;
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(learningDashboardProvider);

    return dashboardAsync.when(
      loading: () => _scaffold(const ClassLoadingSkeleton()),
      error: (_, _) => _buildClassSession(),
      data: (dashboard) {
        if (dashboard.showCompletionCelebration && dashboard.unit != null) {
          return _scaffold(
            ClassPendingActivityChoiceBody(
              unit: dashboard.unit!,
              onStart: _startNextActivity,
              onMaybeLater: () => context.go(AppRoutes.home),
            ),
          );
        }
        return _buildClassSession();
      },
    );
  }

  Widget _buildClassSession() {
    final controllerAsync = ref.watch(classChatControllerProvider(_attempt));

    return _scaffold(
      controllerAsync.when(
        loading: () => const ClassLoadingSkeleton(),
        error: (error, _) {
          if (error is NoUnitAvailableException) {
            return ClassNoActivityBody(
              unitIndex: 0,
              onHome: () => context.go(AppRoutes.home),
            );
          }
          return LoadErrorView(
            error: error,
            onRetry: () {
              ref.invalidate(classSessionBootstrapProvider);
              ref.invalidate(classChatControllerProvider(_attempt));
            },
          );
        },
        data: (controller) => _ClassChatView(
          controller: controller,
          onStartNextActivity: _startNextActivity,
        ),
      ),
    );
  }

  Widget _scaffold(Widget body) => AppNav(
    child: Scaffold(backgroundColor: AppTheme.appBackground, body: body),
  );
}

class _ClassChatView extends ConsumerStatefulWidget {
  const _ClassChatView({
    required this.controller,
    required this.onStartNextActivity,
  });

  final ClassChatController controller;
  final VoidCallback onStartNextActivity;

  @override
  ConsumerState<_ClassChatView> createState() => _ClassChatViewState();
}

class _ClassChatViewState extends ConsumerState<_ClassChatView> {
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  /// Product bug #46: when the step bar moves on, the first message of the new
  /// step stops right under it, and the old messages scroll away above.
  ActivityStep? _lastStep;
  bool _stepJustChanged = false;
  String? _stepStartId;
  final Map<String, GlobalKey> _rowKeys = {};

  /// Messages that were already on screen: they do not play the entrance again
  /// when scrolled back into view.
  final Set<String> _seen = {};

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _lastStep = widget.controller.stepBar.current;
    _seen.addAll(widget.controller.messages.map((m) => m.id));
  }

  @override
  void didUpdateWidget(covariant _ClassChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _lastMessageCount = 0;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _openPicture() => showRevealSheet(
    context,
    unitIndex: widget.controller.unitIndex,
    pieces: widget.controller.unlockedPictureCount,
  );

  void _onControllerChanged() {
    final narrow = MediaQuery.sizeOf(context).width < 640;
    final due = widget.controller.takeRevealSheetDue();
    if (shouldShowRevealSheet(due: due, narrow: narrow)) {
      Future<void>.delayed(revealSheetDelay, () {
        if (mounted) _openPicture();
      });
    }

    if (widget.controller.outcome == ClassSessionOutcome.leave) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.home);
      });
    }
    final step = widget.controller.stepBar.current;
    if (step != _lastStep) {
      _lastStep = step;
      _stepJustChanged = true;
    }
    final messages = widget.controller.messages;
    if (messages.length != _lastMessageCount) {
      final before = _lastMessageCount;
      _lastMessageCount = messages.length;
      if (messages.length < before) _stepStartId = null; // the thread restarted
      if (_stepJustChanged && messages.length > before) {
        _stepStartId = messages[before].id;
        _stepJustChanged = false;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTarget());
      // A picture decodes and a card grows a little after the message appears.
      // Scroll again, so the last card does not stay under the 2/4 badge (QA 14).
      for (final ms in const [250, 700]) {
        Future<void>.delayed(Duration(milliseconds: ms), () {
          if (mounted) _scrollToTarget();
        });
      }
    }
  }

  /// The offset that puts the first message of the current step right under the
  /// step bar, or null when it is not on screen (then the chat goes to the bottom).
  double? _stepTop() {
    final box = _rowKeys[_stepStartId]?.currentContext?.findRenderObject();
    if (box == null) return null;
    final viewport = RenderAbstractViewport.maybeOf(box);
    final offset = viewport?.getOffsetToReveal(box, 0).offset;
    // A small gap, like the top padding of the list.
    return offset == null ? null : offset - 16;
  }

  void _scrollToTarget() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      chatScrollTarget(
        max: _scrollController.position.maxScrollExtent,
        stepTop: _stepTop(),
      ),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final showChoiceReveal =
            widget.controller.outcome == ClassSessionOutcome.choice;
        final isVideoStartCheckpoint =
            widget.controller.messages.length == 1 &&
            widget.controller.messages.first.contentType ==
                ClassChatContentType.checkpoint &&
            widget.controller.messages.first.data['action'] == 'video';

        final activityPoints = ref
            .watch(appConfigProvider)
            .valueOrNull
            ?.rules
            .activityPoints(quizQuestions: widget.controller.quizQuestionCount);

        // The badge floats at the bottom right (design M-C03, M-C05).
        return Stack(
          children: [
            Column(
              children: [
                // Design M-C01: the start screen has the activity name and no
                // points. Design M-C03: the later screens have the points and
                // the step bar, and no name.
                AppHeader(
                  title: isVideoStartCheckpoint
                      ? widget.controller.unitName
                      : '',
                  // The pill shows what THIS activity can earn (design M-C03),
                  // from the server's point rules. Without them, the total.
                  pointsAreActivity: activityPoints != null,
                  points:
                      activityPoints ?? widget.controller.displayedTotalPoints,
                  showBack: true,
                  showPoints: !isVideoStartCheckpoint,
                  onBack: () => context.go(AppRoutes.home),
                  onAskTap: () => openAskTapFor(context, widget.controller),
                ),
                if (!isVideoStartCheckpoint)
                  ActivityStepBar(state: widget.controller.stepBar),
                Expanded(
                  child: Container(
                    color: AppTheme.appBackground,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final showRail = constraints.maxWidth >= 640;

                        if (isVideoStartCheckpoint) {
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1060),
                              child: ClassCheckpointCard(
                                message: widget.controller.messages.first,
                                controller: widget.controller,
                                fillAvailableHeight: true,
                              ),
                            ),
                          );
                        }

                        final chatColumn = ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            20,
                            14,
                            PictureBadge.clearance,
                          ),
                          itemCount:
                              widget.controller.messages.length +
                              (showChoiceReveal ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < widget.controller.messages.length) {
                              final message = widget.controller.messages[index];
                              final animate = !_seen.contains(message.id);
                              // Seen only after the entrance is over, so a rebuild
                              // in between does not cut it short.
                              if (animate) {
                                Future<void>.delayed(
                                  const Duration(milliseconds: 400),
                                  () => _seen.add(message.id),
                                );
                              }
                              return KeyedSubtree(
                                key: _rowKeys.putIfAbsent(
                                  message.id,
                                  GlobalKey.new,
                                ),
                                child: ChatAppear(
                                  animate: animate,
                                  child: ClassChatBubbleRow(
                                    message: message,
                                    controller: widget.controller,
                                  ),
                                ),
                              );
                            }
                            return ClassNextActivityInlineCard(
                              controller: widget.controller,
                              onStartNextActivity: widget.onStartNextActivity,
                            );
                          },
                        );

                        if (!showRail) {
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: Container(
                                color: AppTheme.classroomBackground,
                                child: chatColumn,
                              ),
                            ),
                          );
                        }

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1060),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      60,
                                      14,
                                      0,
                                      14,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 700,
                                      ),
                                      child: Container(
                                        color: AppTheme.classroomBackground,
                                        child: chatColumn,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 260,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      34,
                                      20,
                                      16,
                                      20,
                                    ),
                                    child: ClassRevealRail(
                                      unitIndex: widget.controller.unitIndex,
                                      revealProgress: showChoiceReveal
                                          ? 1
                                          : widget.controller.revealProgress,
                                      studentName:
                                          widget.controller.studentName,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (widget.controller.isAwaitingContinue && !showChoiceReveal)
                  ClassContinueBar(
                    onContinue: widget.controller.continueAfterReview,
                  ),
              ],
            ),
            Positioned(
              right: PictureBadge.margin,
              bottom: PictureBadge.margin,
              child: PictureBadge(
                pieces: widget.controller.unlockedPictureCount,
                unitIndex: widget.controller.unitIndex,
                onTap: _openPicture,
              ),
            ),
          ],
        );
      },
    );
  }
}
