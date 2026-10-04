import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_content_text.dart';
import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/candidate.dart';
import '../../domain/entities/election.dart';
import '../../domain/entities/election_results.dart';
import '../../domain/entities/vote_receipt.dart';
import '../formatters/election_formatters.dart';
import '../providers/election_providers.dart';
import '../widgets/candidate_symbol_tile.dart';

/// Gold for the winner's trophy and rank badge only (never a warning colour).
const _gold = Color(0xFFF4C95D);

/// Results for an ended/closed election: a winner card, the key numbers, a
/// ranked list with bars, and the voter's own choice marked.
///
/// Kept neutral on purpose: only the leader is highlighted (green + label);
/// everyone else uses the same calm teal, never a "lost" colour.
class ElectionResultsPage extends ConsumerWidget {
  const ElectionResultsPage({super.key, required this.electionId});

  final String electionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(electionResultsProvider(electionId));
    // The title, symbols and end date are a nicety: results render even if
    // this lookup fails.
    final election = ref.watch(electionDetailProvider(electionId)).valueOrNull;
    final finished = election?.phase.isFinished ?? true;
    final voted = election?.hasVoted ?? false;
    final receipt =
        voted ? ref.watch(voteReceiptProvider(electionId)).valueOrNull : null;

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
          results: data,
          election: election,
          receipt: receipt,
          finished: finished,
        ),
      ),
    );
  }
}

class _ResultsBody extends StatefulWidget {
  const _ResultsBody({
    required this.results,
    required this.election,
    required this.receipt,
    required this.finished,
  });

  final ElectionResults results;
  final Election? election;
  final VoteReceipt? receipt;
  final bool finished;

  @override
  State<_ResultsBody> createState() => _ResultsBodyState();
}

class _ResultsBodyState extends State<_ResultsBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: show the final state straight away.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Progress 0..1 of the part of the animation between [begin] and [end].
  double _step(double begin, double end) => Interval(
        begin,
        end,
        curve: Curves.easeOutCubic,
      ).transform(_controller.value);

  Candidate? _info(String id) {
    for (final candidate
        in widget.election?.candidates ?? const <Candidate>[]) {
      if (candidate.id == id) return candidate;
    }
    return null;
  }

  String _summary(
    BuildContext context,
    List<CandidateResult> leaders,
    String title,
  ) {
    final l10n = context.l10n;
    final total = widget.results.totalVotes;
    if (total == 0 || leaders.isEmpty) return l10n.resultsSummaryNone(title);
    if (leaders.length > 1) return l10n.resultsSummaryTie(title, total);
    final winner = leaders.first;
    return l10n.resultsSummary(
      title,
      winner.name,
      ElectionFormatters.percentage(winner.percentage),
      l10n.resultsVotes(winner.votes),
      total,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final results = widget.results;
    final candidates = results.candidates;
    final title = widget.election?.title ?? l10n.resultsHeading;

    if (candidates.isEmpty) {
      return VoteChainMessageView(
        message: l10n.resultsEmpty,
        icon: AppIcons.barChart,
        iconColor: AppColors.textSecondary,
      );
    }

    final topVotes = candidates.first.votes;
    final leaders = topVotes > 0
        ? candidates.where((c) => c.votes == topVotes).toList()
        : <CandidateResult>[];
    final tie = leaders.length > 1;
    final margin = !tie && topVotes > 0 && candidates.length > 1
        ? topVotes - candidates[1].votes
        : null;
    final myChoice = widget.receipt?.candidateId;
    final explorerUrl = widget.receipt?.explorerUrl;

    int rankOf(int index) {
      var rank = index;
      while (
          rank > 0 && candidates[rank - 1].votes == candidates[index].votes) {
        rank--;
      }
      return rank + 1;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final enter = _step(0, 0.25);

        return ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          children: [
            ContentText(title, style: textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.md),
            Opacity(
              opacity: enter,
              child: Transform.translate(
                offset: Offset(0, (1 - enter) * 16),
                child: _HeroCard(
                  finished: widget.finished,
                  total: results.totalVotes,
                  leaders: leaders,
                  candidateCount: candidates.length,
                  info: _info,
                  myChoice: myChoice,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _StatsGrid(
              total: results.totalVotes,
              margin: margin,
              endedOn: widget.election == null
                  ? null
                  : ElectionFormatters.shortDate(widget.election!.endDate),
              candidates: candidates.length,
            ),
            if (candidates.length == 2 && results.totalVotes > 0) ...[
              const SizedBox(height: AppSpacing.lg),
              _SectionTitle(l10n.resultsComparison),
              const SizedBox(height: AppSpacing.sm),
              _Comparison(
                first: candidates[0],
                second: candidates[1],
                progress: _step(0.1, 0.7),
                highlightLeader: widget.finished && !tie,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            _SectionTitle(l10n.resultsRanking),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < candidates.length; i++) ...[
              _RankedRow(
                result: candidates[i],
                info: _info(candidates[i].candidateId),
                rank: rankOf(i),
                isLeader: widget.finished &&
                    topVotes > 0 &&
                    candidates[i].votes == topVotes,
                isMine: candidates[i].candidateId == myChoice &&
                    !(leaders.length == 1 &&
                        leaders.first.candidateId == myChoice),
                progress: _step(0.1 + i * 0.04, 0.65 + i * 0.04),
              ),
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            ],
            if (explorerUrl != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _VerifiedStrip(url: explorerUrl),
            ],
            const SizedBox(height: AppSpacing.md),
            VoteChainSecondaryButton(
              label: l10n.resultsCopy,
              icon: AppIcons.contentCopy,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final done = l10n.resultsCopied;
                await Clipboard.setData(
                  ClipboardData(text: _summary(context, leaders, title)),
                );
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(done)));
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
    );
  }
}

/// A candidate's symbol picture, or their initials when there is none.
Widget _candidateMark({
  required Candidate? info,
  required CandidateResult result,
  required double size,
}) {
  if (CandidateSymbolTile.hasImage(info?.symbolImage)) {
    return CandidateSymbolTile(dataUri: info!.symbolImage, size: size);
  }
  final words = result.name.trim().split(RegExp(r'\s+'));
  final initials = words
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.characters.first.toUpperCase())
      .join();
  return VoteChainInitialsAvatar(initials: initials, size: size);
}

// ---------------------------------------------------------------- hero

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.finished,
    required this.total,
    required this.leaders,
    required this.candidateCount,
    required this.info,
    required this.myChoice,
  });

  final bool finished;
  final int total;
  final List<CandidateResult> leaders;
  final int candidateCount;
  final Candidate? Function(String id) info;
  final String? myChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return VoteChainSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              VoteChainStatusBadge(
                label: l10n.resultsOfficial,
                color: AppColors.primaryDisplay,
                icon: AppIcons.verifiedUser,
              ),
              VoteChainStatusBadge(
                label: finished ? l10n.resultsEnded : l10n.resultsInProgress,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (total == 0 || leaders.isEmpty)
            _HeroMessage(
              icon: AppIcons.barChart,
              title: l10n.resultsNoVotesTitle,
              body: l10n.resultsNoVotesBody,
            )
          else if (leaders.length > 1)
            _HeroTie(leaders: leaders, info: info)
          else
            _HeroWinner(
              winner: leaders.first,
              info: info(leaders.first.candidateId),
              label: candidateCount == 1
                  ? l10n.resultsUncontested
                  : finished
                      ? l10n.resultsWinner
                      : l10n.resultsLeading,
              youVoted: leaders.first.candidateId == myChoice,
            ),
        ],
      ),
    );
  }
}

class _HeroMessage extends StatelessWidget {
  const _HeroMessage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroTie extends StatelessWidget {
  const _HeroTie({required this.leaders, required this.info});

  final List<CandidateResult> leaders;
  final Candidate? Function(String id) info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.resultsTied, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.resultsTiedBody,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final leader in leaders)
              SizedBox(
                width: 84,
                child: Column(
                  children: [
                    _candidateMark(
                      info: info(leader.candidateId),
                      result: leader,
                      size: 64,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ContentText(
                      leader.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroWinner extends StatelessWidget {
  const _HeroWinner({
    required this.winner,
    required this.info,
    required this.label,
    required this.youVoted,
  });

  final CandidateResult winner;
  final Candidate? info;
  final String label;
  final bool youVoted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // A soft green glow behind the symbol.
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryDisplay.withValues(alpha: 0.18),
                          AppColors.primaryDisplay.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                  _candidateMark(info: info, result: winner, size: 88),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        shape: BoxShape.circle,
                        border: Border.all(color: _gold, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        size: 18,
                        color: _gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: textTheme.labelLarge?.copyWith(
                      color: _gold,
                      letterSpacing: context.tracking(1.5),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ContentText(
                    winner.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineMedium,
                  ),
                  if (winner.party != null)
                    ContentText(
                      winner.party!.toUpperCase(),
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.primaryDisplay,
                        letterSpacing: context.tracking(1),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(
                        ElectionFormatters.percentage(winner.percentage),
                        style: textTheme.headlineLarge?.copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDisplay,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          l10n.resultsVotes(winner.votes),
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (youVoted) ...[
          const SizedBox(height: AppSpacing.sm),
          VoteChainStatusBadge(
            label: l10n.resultsYouVotedFor,
            color: AppColors.brandSecondary,
            icon: AppIcons.checkCircle,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- stats

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.total,
    required this.margin,
    required this.endedOn,
    required this.candidates,
  });

  final int total;
  final int? margin;
  final String? endedOn;
  final int candidates;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final tiles = [
      (AppIcons.howToVote, l10n.resultsStatTotal, '$total'),
      (
        AppIcons.barChart,
        l10n.resultsStatMargin,
        margin == null ? '—' : l10n.resultsMarginVotes(margin!),
      ),
      (AppIcons.event, l10n.resultsStatEnded, endedOn ?? '—'),
      (AppIcons.groups, l10n.resultsStatCandidates, '$candidates'),
    ];

    Widget row(int a, int b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _StatTile(tiles[a])),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(child: _StatTile(tiles[b])),
            ],
          ),
        );

    return Column(
      children: [
        row(0, 1),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        row(2, 3),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.data);

  final (IconData, String, String) data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 2,
        vertical: AppSpacing.md - 2,
      ),
      child: Row(
        children: [
          Icon(data.$1, size: 22, color: AppColors.brandTertiary),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.$3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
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

// ---------------------------------------------------------------- chart

/// One bar split between the top two candidates: the quickest way to see a
/// two-way race. Names and votes only (the percentages are in the cards
/// above and below). Even at 100/0 both sides stay visible: a candidate with
/// no votes keeps a small marker in their colour.
class _Comparison extends StatelessWidget {
  const _Comparison({
    required this.first,
    required this.second,
    required this.progress,
    required this.highlightLeader,
  });

  final CandidateResult first;
  final CandidateResult second;
  final double progress;
  final bool highlightLeader;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final firstColor =
        highlightLeader ? AppColors.primaryDisplay : AppColors.brandSecondary;
    const secondColor = AppColors.brandSecondary;

    Widget label(CandidateResult r, Color color, CrossAxisAlignment align) =>
        Expanded(
          child: Column(
            crossAxisAlignment: align,
            children: [
              ContentText(
                r.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge,
              ),
              Text(
                l10n.resultsVotes(r.votes),
                style: textTheme.titleMedium?.copyWith(color: color),
              ),
            ],
          ),
        );

    Widget segment(CandidateResult r, Color color) => r.votes > 0
        ? Expanded(flex: r.votes, child: Container(color: color))
        : Container(width: 6, color: color);

    return VoteChainSurfaceCard(
      child: Column(
        children: [
          Row(
            children: [
              label(first, firstColor, CrossAxisAlignment.start),
              label(second, secondColor, CrossAxisAlignment.end),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Opacity(
            opacity: progress,
            child: ClipRRect(
              borderRadius: AppRadius.pillBorder,
              child: SizedBox(
                height: 20,
                child: Row(
                  children: [
                    segment(first, firstColor),
                    const SizedBox(width: 3),
                    segment(second, secondColor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankedRow extends StatelessWidget {
  const _RankedRow({
    required this.result,
    required this.info,
    required this.rank,
    required this.isLeader,
    required this.isMine,
    required this.progress,
  });

  final CandidateResult result;
  final Candidate? info;
  final int rank;
  final bool isLeader;
  final bool isMine;

  /// 0..1: how far the bar has grown.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final color =
        isLeader ? AppColors.primaryDisplay : AppColors.brandSecondary;
    final percent = ElectionFormatters.percentage(result.percentage);
    final fraction =
        (result.percentage / 100).clamp(0, 1).toDouble() * progress;

    return Semantics(
      container: true,
      label: l10n.resultsRowSemantics(
        result.name,
        rank,
        l10n.resultsVotes(result.votes),
        percent,
      ),
      excludeSemantics: true,
      child: VoteChainSurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.md - 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _RankBadge(rank: rank, highlight: isLeader),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                _candidateMark(info: info, result: result, size: 44),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ContentText(
                        result.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (result.party != null)
                        ContentText(
                          result.party!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      percent,
                      style: textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.resultsVotes(result.votes),
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadius.pillBorder,
              child: Stack(
                children: [
                  Container(height: 10, color: AppColors.surfaceContainerHigh),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: fraction,
                    child: Container(height: 10, color: color),
                  ),
                ],
              ),
            ),
            if (isMine) ...[
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
              VoteChainStatusBadge(
                label: l10n.resultsYourVote,
                color: AppColors.brandSecondary,
                icon: AppIcons.checkCircle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank, required this.highlight});

  final int rank;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight ? _gold : AppColors.textSecondary;

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: highlight ? 1.5 : 1),
      ),
      // Latin digits in the Latin face, also on an Urdu screen.
      child: ContentText(
        '$rank',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

// ---------------------------------------------------------------- verify

/// Shown only when the voter has a confirmed blockchain receipt to open.
/// Deliberately quiet: a secondary action, not a headline.
class _VerifiedStrip extends StatelessWidget {
  const _VerifiedStrip({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + AppSpacing.xs,
          ),
          child: Row(
            children: [
              const Icon(
                AppIcons.verifiedUser,
                size: 22,
                color: AppColors.brandTertiary,
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.resultsVerifiedTitle,
                      style: textTheme.labelLarge,
                    ),
                    Text(
                      l10n.resultsVerifiedAction,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.brandTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                AppIcons.link,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
