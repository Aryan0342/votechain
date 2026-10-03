import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../theme/app_typography.dart';

/// Step 2 of 4 progress header for identity verification.
class VerificationStepHeader extends StatelessWidget {
  const VerificationStepHeader({
    super.key,
    this.currentStep = 2,
    this.totalSteps = 4,
    this.stepLabel,
  });

  final int currentStep;
  final int totalSteps;

  /// Defaults to the translated "Identity Verification".
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = currentStep / totalSteps;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryDisplay.withValues(alpha: 0.1),
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(
                    color: AppColors.primaryDisplay.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  context.l10n.stepOf(currentStep, totalSteps),
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryDisplay,
                    letterSpacing: context.tracking(1),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                stepLabel ?? context.l10n.verifyStepLabel,
                textAlign: TextAlign.end,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: AppColors.surfaceVariant,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryDisplay,
            ),
          ),
        ),
      ],
    );
  }
}
