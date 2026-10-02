// Stitch: recording-vote.png

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../theme/app_animations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';

/// Processing state shown while the ballot `POST` is in flight.
class RecordingVoteView extends StatelessWidget {
  const RecordingVoteView({super.key});

  static const double _ringSize = 168;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          Text(
            'Recording Your Vote',
            textAlign: TextAlign.center,
            style: textTheme.displayMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Please wait while your vote is securely recorded on the '
            'tamper-evident VoteChain ledger.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            width: _ringSize,
            height: _ringSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox.expand(
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                    color: AppColors.primaryDisplay,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    semanticsLabel: 'Recording your vote',
                  ),
                ),
                const Icon(
                  AppIcons.ballot,
                  size: AppSpacing.xxl,
                  color: AppColors.primaryDisplay,
                )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .fade(
                      begin: 0.6,
                      end: 1,
                      duration: AppAnimations.processingLoop,
                      curve: AppAnimations.standard,
                    ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const _RecordingStep(
            label: 'Selection confirmed',
            state: _StepState.done,
          ),
          const _RecordingStep(
            label: 'Recording on the VoteChain ledger',
            caption: 'Chaining your ballot to the previous receipt…',
            state: _StepState.active,
          ),
          const _RecordingStep(
            label: 'Issuing your receipt',
            state: _StepState.pending,
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.errorContainer.withValues(alpha: 0.2),
              borderRadius: AppRadius.pillBorder,
              border: Border.all(
                color: AppColors.errorText.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  AppIcons.shield,
                  color: AppColors.errorText,
                  size: AppSpacing.lg - 4,
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Your vote cannot be modified once confirmed.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.errorText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _StepState { done, active, pending }

class _RecordingStep extends StatelessWidget {
  const _RecordingStep({
    required this.label,
    required this.state,
    this.caption,
  });

  final String label;
  final String? caption;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isActive = state == _StepState.active;

    final Widget indicator;
    switch (state) {
      case _StepState.done:
        indicator = const Icon(
          AppIcons.checkCircle,
          color: AppColors.primaryDisplay,
        );
      case _StepState.active:
        indicator = const SizedBox(
          width: AppSpacing.md + 2,
          height: AppSpacing.md + 2,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primaryDisplay,
          ),
        );
      case _StepState.pending:
        indicator = Container(
          width: AppSpacing.sm,
          height: AppSpacing.sm,
          decoration: const BoxDecoration(
            color: AppColors.textSecondary,
            shape: BoxShape.circle,
          ),
        );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: AppSpacing.xl + AppSpacing.sm,
            height: AppSpacing.xl + AppSpacing.sm,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppColors.primaryContainer.withValues(alpha: 0.25)
                  : AppColors.surfaceContainerHigh,
            ),
            child: indicator,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.titleMedium?.copyWith(
                    color: isActive
                        ? AppColors.primaryDisplay
                        : state == _StepState.pending
                            ? AppColors.textSecondary
                            : AppColors.onSurface,
                  ),
                ),
                if (caption != null)
                  Text(caption!, style: textTheme.labelMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
