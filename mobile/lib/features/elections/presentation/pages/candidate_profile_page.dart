// Stitch: candidate-profile.png

import '../../../../shared/widgets/votechain_content_text.dart';
import '../widgets/candidate_symbol_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/candidate.dart';
import '../../domain/entities/election.dart';
import '../providers/election_providers.dart';
import '../widgets/election_bottom_bar.dart';
import '../../../../l10n/l10n.dart';

/// Candidate Profile — name, party, symbol and manifesto.
class CandidateProfilePage extends ConsumerWidget {
  const CandidateProfilePage({
    super.key,
    required this.electionId,
    required this.candidateId,
  });

  final String electionId;
  final String candidateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final election = ref.watch(electionDetailProvider(electionId));

    return Scaffold(
      appBar: VoteChainAppBar(
        showBack: true,
        centerTitle: context.l10n.candidateProfileTitle,
      ),
      body: election.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () => ref.invalidate(electionDetailProvider(electionId)),
        ),
        data: (data) {
          final candidate = data.candidateById(candidateId);
          if (candidate == null) {
            return VoteChainMessageView(
              title: context.l10n.candidateMissingTitle,
              message: context.l10n.candidateMissingBody,
            );
          }
          return _ProfileBody(election: data, candidate: candidate);
        },
      ),
      bottomNavigationBar: election.maybeWhen(
        data: (data) {
          if (!data.canVote || data.candidateById(candidateId) == null) {
            return null;
          }
          return ElectionBottomBar(
            children: [
              Row(
                children: [
                  Expanded(
                    child: VoteChainSecondaryButton(
                      label: context.l10n.commonBack,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Expanded(
                    flex: 2,
                    child: VoteChainPrimaryButton(
                      label: context.l10n.candidateSelect,
                      icon: AppIcons.checkCircle,
                      onPressed: () {
                        ref
                            .read(ballotSelectionProvider(electionId).notifier)
                            .state = candidateId;
                        context.pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        orElse: () => null,
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.election, required this.candidate});

  final Election election;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: [
        Center(
          child: VoteChainInitialsAvatar(
            initials: candidate.initials,
            size: 112,
            ringColor: AppColors.primaryDisplay,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ContentText(
          candidate.name,
          textAlign: TextAlign.center,
          style: textTheme.displayMedium,
        ),
        if (candidate.party != null) ...[
          const SizedBox(height: AppSpacing.xs),
          ContentText(
            candidate.party!,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.primaryDisplay,
            ),
          ),
        ],
        if (CandidateSymbolTile.hasImage(candidate.symbolImage)) ...[
          const SizedBox(height: AppSpacing.md),
          Center(
            child: CandidateSymbolTile(
              dataUri: candidate.symbolImage,
              size: 96,
              semanticLabel: candidate.symbol,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _MetaItem(icon: AppIcons.accountBalance, label: election.title),
            if (candidate.symbol != null)
              _MetaItem(
                icon: AppIcons.flag,
                label: context.l10n.candidateSymbol(
                  String.fromCharCodes(
                      [0x2066, ...candidate.symbol!.codeUnits, 0x2069]),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        VoteChainSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    AppIcons.description,
                    color: AppColors.primaryDisplay,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(context.l10n.candidateManifesto,
                      style: textTheme.headlineSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                candidate.manifesto ?? context.l10n.candidateNoManifesto,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSpacing.md, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
      ],
    );
  }
}
