import 'package:flutter/material.dart';

import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../domain/entities/election.dart';
import '../formatters/election_formatters.dart';
import '../../../../l10n/l10n.dart';

/// Phase badge (Active / Upcoming / Ended / Closed).
class ElectionPhaseBadge extends StatelessWidget {
  const ElectionPhaseBadge({super.key, required this.phase, this.label});

  final ElectionPhase phase;

  /// Overrides the default phase label (e.g. "Live election").
  final String? label;

  static Color colorFor(ElectionPhase phase) {
    switch (phase) {
      case ElectionPhase.active:
        return AppColors.primaryDisplay;
      case ElectionPhase.upcoming:
        return AppColors.warning;
      case ElectionPhase.ended:
      case ElectionPhase.closed:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return VoteChainStatusBadge(
      label: label ?? ElectionFormatters.phaseLabel(context.l10n, phase),
      color: colorFor(phase),
      showDot: phase == ElectionPhase.active,
    );
  }
}

/// "Voted" badge shown when the voter has already cast a ballot.
class VotedBadge extends StatelessWidget {
  const VotedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return VoteChainStatusBadge(
      label: context.l10n.homeStatVoted,
      color: AppColors.brandSecondary,
      icon: AppIcons.checkCircleFilled,
    );
  }
}
