import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

/// Sticky bottom action area for election flow screens.
class ElectionBottomBar extends StatelessWidget {
  const ElectionBottomBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm + AppSpacing.xs,
            AppSpacing.screenHorizontal,
            AppSpacing.sm + AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
