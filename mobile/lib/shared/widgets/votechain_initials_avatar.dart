import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';

/// Circular initials avatar used in place of candidate photos.
class VoteChainInitialsAvatar extends StatelessWidget {
  const VoteChainInitialsAvatar({
    super.key,
    required this.initials,
    this.size = 64,
    this.accentColor = AppColors.primaryDisplay,
    this.ringColor,
    this.showCheck = false,
  });

  final String initials;
  final double size;

  /// Initials and tinted fill color.
  final Color accentColor;

  /// Optional outer ring (e.g. Emerald on the confirm screen).
  final Color? ringColor;

  /// Shows a small check badge at the bottom-right (selected state).
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final badgeSize = size * 0.32;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh,
              gradient: RadialGradient(
                colors: [
                  accentColor.withValues(alpha: 0.22),
                  accentColor.withValues(alpha: 0.06),
                ],
              ),
              border: Border.all(
                color: ringColor ?? AppColors.borderSubtle,
                width: ringColor == null ? 1 : 3,
              ),
            ),
            child: Text(
              initials,
              style: textTheme.headlineMedium?.copyWith(
                color: accentColor,
                fontSize: size * 0.34,
                height: 1,
              ),
            ),
          ),
          if (showCheck)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryDisplay,
                  border: Border.all(
                    color: AppColors.surfaceContainer,
                    width: 2,
                  ),
                ),
                child: Icon(
                  AppIcons.checkCircleFilled,
                  size: badgeSize - 6,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
