import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// Quiet secondary action that still looks like something to press: a soft
/// blue button instead of loose blue text.
class VoteChainTextButton extends StatelessWidget {
  const VoteChainTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool expanded;

  /// Light blue on the dark blue tint: readable without shouting.
  static const _foreground = Color(0xFF93C5FD);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final child = TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: _foreground,
        backgroundColor: AppColors.secondaryContainer,
        minimumSize: Size(
          expanded ? double.infinity : 0,
          AppSpacing.touchTargetMin,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorder,
          side: BorderSide(
            color: AppColors.brandSecondary.withValues(alpha: 0.35),
          ),
        ),
        textStyle: textTheme.labelLarge?.copyWith(color: _foreground),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}
