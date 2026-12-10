import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/dashed_circle.dart';
import '../../models/activity_step.dart';

/// The step bar under the header: 1 Watch, 2 Make, 3 Quiz, 4 Results (Figma "Step
/// tracker" in Class Header mobile v3). The current step is a 32 dot with a 4 px
/// light ring, a done step a 24 purple dot with a check, the others a 24 white dot
/// with a grey border. Labels are Label 14 (dark purple when current, else grey).
/// The line between two steps is 2 high, purple after a done step.
class ActivityStepBar extends StatelessWidget {
  const ActivityStepBar({super.key, required this.state, this.onStepTap});

  final ActivityStepBarState state;

  /// A finished step and the current step can be tapped (the chat goes back to
  /// it). A step not reached yet does nothing.
  final ValueChanged<ActivityStep>? onStepTap;

  static const _purple = Color(0xFF5B5BD6);
  static const _accent = Color(0xFF3E3EA8);
  static const _ring = Color(0xFFE8E8FB);
  static const _line = Color(0xFFDEDEE3);
  static const _nextBorder = Color(0xFFC3C3CC);
  static const _secondary = Color(0xFF6E6E7A);
  static const _laterText = Color(0xFF9A5B00);
  static const _laterLine = Color(0xFFE8A13B);
  static const _laterFill = Color(0xFFFCEFD6);

  String _label(BuildContext context, ActivityStep step) => switch (step) {
    ActivityStep.watch => context.l10n.classStepWatch,
    ActivityStep.make =>
      state.skipped.contains(step)
          ? context.l10n.classStepMakeLater
          : context.l10n.classStepMake,
    ActivityStep.quiz => context.l10n.classStepQuiz,
    ActivityStep.results => context.l10n.classStepResults,
  };

  @override
  Widget build(BuildContext context) {
    final steps = ActivityStep.values;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 11),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _node(context, steps[i], i + 1),
            if (i < steps.length - 1)
              Expanded(
                child: Padding(
                  // The dots are 32 high, so the line is at 15.
                  padding: const EdgeInsets.only(top: 15, left: 4, right: 4),
                  child: Container(
                    key: const ValueKey('step-connector'),
                    height: 2,
                    // A step put off counts as passed (Figma "Make · later").
                    color:
                        state.done.contains(steps[i]) ||
                            state.skipped.contains(steps[i])
                        ? _purple
                        : _line,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _node(BuildContext context, ActivityStep step, int number) {
    final done = state.done.contains(step);
    final current = state.current == step;
    final skipped = state.skipped.contains(step);
    final kind = done
        ? 'done'
        : skipped
        ? 'skipped'
        : (current ? 'current' : 'todo');
    final tap = onStepTap;
    return GestureDetector(
      key: ValueKey('step-${step.name}-$kind'),
      behavior: HitTestBehavior.opaque,
      onTap: tap != null && (done || current || skipped)
          ? () => tap(step)
          : null,
      child: _nodeBody(
        context,
        step,
        number,
        done: done,
        current: current,
        skipped: skipped,
      ),
    );
  }

  Widget _nodeBody(
    BuildContext context,
    ActivityStep step,
    int number, {
    required bool done,
    required bool current,
    required bool skipped,
  }) {
    final dot = skipped
        ? DashedCircle(
            size: 24,
            color: _laterLine,
            fill: _laterFill,
            child: Text('$number', style: AppText.caption(color: _laterText)),
          )
        : current
        ? Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _purple,
              shape: BoxShape.circle,
              border: Border.all(color: _ring, width: 4),
            ),
            child: Text('$number', style: AppText.label(color: Colors.white)),
          )
        : Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done ? _purple : Colors.white,
              shape: BoxShape.circle,
              border: done ? null : Border.all(color: _nextBorder, width: 1.5),
            ),
            child: done
                ? const AppIcon(AppIcons.check, size: 12, color: Colors.white)
                : Text('$number', style: AppText.caption(color: _secondary)),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The dot sits in a 32 high row, so every label is at the same height.
        SizedBox(height: 32, child: Center(child: dot)),
        const SizedBox(height: 4),
        Text(
          _label(context, step),
          style: AppText.label(
            color: skipped
                ? _laterText
                : current
                ? _accent
                : _secondary,
          ),
        ),
      ],
    );
  }
}
