import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme_extensions.dart';

/// Pill status badge — Stitch "Active" / "Upcoming" / "Completed" chips.
class VoteChainStatusBadge extends StatelessWidget {
  const VoteChainStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.showDot = false,
    this.icon,
  });

  final String label;

  /// Accent color for text, dot and tinted background.
  final Color color;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.badgePaddingHorizontal + AppSpacing.xs,
        vertical: AppSpacing.badgePaddingVertical,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: AppSpacing.sm - 2,
              height: AppSpacing.sm - 2,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          if (icon != null) ...[
            Icon(icon, size: AppSpacing.md, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: context.appTypography.statusBadge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
