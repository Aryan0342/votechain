import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../l10n/l10n.dart';

/// Numbered horizontal stepper — Stitch "Identity → Ballot → Review → Ledger".
class VoteChainProgressStepper extends StatelessWidget {
  const VoteChainProgressStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
  });

  final List<String> steps;

  /// Zero-based index of the active step; earlier steps render as complete.
  final int currentIndex;

  static const double _circleSize = 36;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final children = <Widget>[];

    for (var i = 0; i < steps.length; i++) {
      final isComplete = i < currentIndex;
      final isCurrent = i == currentIndex;
      final reached = isComplete || isCurrent;

      children.add(
        SizedBox(
          width: _circleSize * 2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _circleSize,
                height: _circleSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? AppColors.primaryDisplay
                      : isComplete
                          ? AppColors.primaryContainer
                          : AppColors.surfaceContainerHigh,
                ),
                child: Text(
                  '${i + 1}',
                  style: textTheme.labelLarge?.copyWith(
                    color: reached
                        ? AppColors.onPrimaryContainer
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                steps[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: reached
                      ? AppColors.primaryDisplay
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );

      if (i < steps.length - 1) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Container(
                height: 2,
                color: i < currentIndex
                    ? AppColors.primaryDisplay.withValues(alpha: 0.6)
                    : AppColors.surfaceContainerHigh,
              ),
            ),
          ),
        );
      }
    }

    return Semantics(
      label: context.l10n.stepSemantics(
        currentIndex + 1,
        steps.length,
        steps[currentIndex],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}
