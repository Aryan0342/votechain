import '../../../../shared/widgets/votechain_content_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/election_results.dart';
import '../formatters/election_formatters.dart';
import '../providers/election_providers.dart';
import '../../../../l10n/l10n.dart';

/// Results for an ended/closed election — votes and share per candidate.
class ElectionResultsPage extends ConsumerWidget {
  const ElectionResultsPage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(electionResultsProvider(electionId));
    // Title is a nicety — results render even if this lookup fails.
    final election = ref.watch(electionDetailProvider(electionId)).valueOrNull;
    final title = election?.title;
    // A winner is only shown in green once voting is over; while it is still
    // running every bar is the same neutral blue.
    final finished = election?.phase.isFinished ?? true;

    return Scaffold(
      appBar: VoteChainAppBar(
          showBack: true, centerTitle: context.l10n.resultsTitle),
      body: results.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () => ref.invalidate(electionResultsProvider(electionId)),
        ),
        data: (data) => _ResultsBody(
          title: title,
          results: data,
          finished: finished,
        ),
      ),
    );
  }
}

class _ResultsBody extends StatelessWidget {
  const _ResultsBody({
    required this.title,
    required this.results,
    required this.finished,
  });

  final String? title;
  final ElectionResults results;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final leaderVotes =
        results.candidates.isEmpty ? 0 : results.candidates.first.votes;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: [
        ContentText(
          title ?? context.l10n.homeElectionResults,
          style: textTheme.headlineLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const Icon(
              AppIcons.howToVote,
              size: AppSpacing.md + 2,
              color: AppColors.primaryDisplay,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              context.l10n.resultsVotesCast(results.totalVotes),
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (results.candidates.isEmpty)
          VoteChainMessageView(
            message: context.l10n.resultsEmpty,
            icon: AppIcons.barChart,
            iconColor: AppColors.textSecondary,
          )
        else
          VoteChainSurfaceCard(
            child: Column(
              children: [
                for (var i = 0; i < results.candidates.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.lg),
                  _ResultRow(
                    result: results.candidates[i],
                    isLeader: finished &&
                        leaderVotes > 0 &&
                        results.candidates[i].votes == leaderVotes,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.isLeader});

  final CandidateResult result;
  final bool isLeader;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color =
        isLeader ? AppColors.primaryDisplay : AppColors.brandSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ContentText(result.name, style: textTheme.titleMedium),
                  if (result.party != null)
                    ContentText(result.party!, style: textTheme.labelMedium),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  ElectionFormatters.percentage(result.percentage),
                  style: textTheme.titleLarge?.copyWith(color: color),
                ),
                Text(
                  context.l10n.resultsVotes(result.votes),
                  style: textTheme.labelMedium,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: AppRadius.pillBorder,
          child: LinearProgressIndicator(
            value: (result.percentage / 100).clamp(0, 1).toDouble(),
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.surfaceContainerHigh,
            semanticsLabel: context.l10n.resultsShare(result.name),
            semanticsValue: ElectionFormatters.percentage(result.percentage),
          ),
        ),
      ],
    );
  }
}
