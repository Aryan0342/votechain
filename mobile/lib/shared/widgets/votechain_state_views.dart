import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';
import 'votechain_secondary_button.dart';
import '../../l10n/l10n.dart';
import '../../l10n/error_messages.dart';

/// Centered loading indicator for async screens.
class VoteChainLoadingView extends StatelessWidget {
  const VoteChainLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primaryDisplay),
    );
  }
}

/// Centered icon + message with an optional action (errors / empty states).
class VoteChainMessageView extends StatelessWidget {
  const VoteChainMessageView({
    super.key,
    required this.message,
    this.title,
    this.icon = AppIcons.error,
    this.iconColor = AppColors.errorText,
    this.actionLabel,
    this.onAction,
  }) : isError = false;

  /// Error view with a "Try again" action.
  const VoteChainMessageView.error({
    super.key,
    required this.message,
    this.onAction,
  })  : title = null,
        icon = AppIcons.error,
        iconColor = AppColors.errorText,
        actionLabel = null,
        isError = true;

  final String message;
  final String? title;
  final IconData icon;
  final Color iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The error variant fills in its (translated) title and "Try again".
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = isError ? context.l10n.commonSomethingWrong : this.title;
    final actionLabel =
        isError ? context.l10n.commonTryAgain : this.actionLabel;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSpacing.xxl, color: iconColor),
            const SizedBox(height: AppSpacing.md),
            if (title != null) ...[
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              context.localize(message),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              VoteChainSecondaryButton(
                label: actionLabel,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Section title with the Stitch Emerald accent bar ("About this Election").
class VoteChainSectionTitle extends StatelessWidget {
  const VoteChainSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: AppSpacing.xs,
          height: AppSpacing.lg,
          decoration: BoxDecoration(
            color: AppColors.primaryDisplay,
            borderRadius: BorderRadius.circular(AppSpacing.xs / 2),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ],
    );
  }
}
