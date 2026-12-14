import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/error_messages.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../authentication/domain/failures/auth_failure.dart';
import '../../../elections/presentation/formatters/election_formatters.dart';
import '../../data/candidate_data.dart';
import '../../domain/candidate_concerns.dart';

extension ConcernLabels on BuildContext {
  String concernCategory(ConcernCategory category) => switch (category) {
        ConcernCategory.resultCount => l10n.concernCatResult,
        ConcernCategory.ineligibleVoter => l10n.concernCatIneligible,
        ConcernCategory.votersBlocked => l10n.concernCatBlocked,
        ConcernCategory.votesMissing => l10n.concernCatMissing,
        ConcernCategory.other => l10n.concernCatOther,
      };
}

/// "Concerns" tab: the candidate's concerns and the election office's answers.
class CandidateConcernsTab extends ConsumerWidget {
  const CandidateConcernsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concerns = ref.watch(candidateConcernsProvider);
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      color: AppColors.primaryDisplay,
      onRefresh: () async {
        ref.invalidate(candidateConcernsProvider);
        try {
          await ref.read(candidateConcernsProvider.future);
        } catch (_) {}
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.lg,
        ),
        children: [
          Text(
            context.l10n.candTabConcerns,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.concernsIntro,
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          VoteChainPrimaryButton(
            label: context.l10n.concernsRaise,
            icon: Icons.edit_note_rounded,
            onPressed: () => showConcernForm(context, ref),
          ),
          const SizedBox(height: AppSpacing.lg),
          concerns.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child:
                    CircularProgressIndicator(color: AppColors.primaryDisplay),
              ),
            ),
            error: (_, __) => Text(context.l10n.candLoadError),
            data: (items) => items.isEmpty
                ? VoteChainSurfaceCard(
                    child: Column(
                      children: [
                        const Icon(Icons.support_agent_rounded,
                            size: 40, color: AppColors.textSecondary),
                        const SizedBox(height: AppSpacing.md),
                        Text(context.l10n.concernsEmptyTitle,
                            style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          context.l10n.concernsEmptyBody,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium
                              ?.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (final item in items) ...[
                        _ConcernCard(concern: item),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConcernCard extends ConsumerWidget {
  const _ConcernCard({required this.concern});

  final Concern concern;

  (String, Color) _status(BuildContext context) => switch (concern.status) {
        ConcernStatus.open => (
            context.l10n.concernStatusOpen,
            AppColors.brandTertiary
          ),
        ConcernStatus.underReview => (
            context.l10n.concernStatusReview,
            const Color(0xFFB45309)
          ),
        ConcernStatus.resolved => (
            context.l10n.concernStatusResolved,
            AppColors.primaryDisplay
          ),
        ConcernStatus.rejected => (
            context.l10n.concernStatusRejected,
            AppColors.onSurfaceVariant
          ),
      };

  String? _auditText(BuildContext context) => switch (concern.auditVerdict) {
        'verified' => context.l10n.concernAuditVerified,
        'review' => context.l10n.concernAuditReview,
        'discrepancy' => context.l10n.concernAuditDiscrepancy,
        _ => null,
      };

  Future<void> _reopen(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.concernReopened;
    try {
      await ref.read(candidateRemoteDataSourceProvider).reopenConcern(concern.id);
      ref.invalidate(candidateConcernsProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done)));
    } on AuthFailure catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final (label, color) = _status(context);
    final audit = _auditText(context);

    return VoteChainSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(concern.subject, style: textTheme.titleMedium)),
              const SizedBox(width: AppSpacing.sm),
              VoteChainStatusBadge(label: label, color: color),
            ],
          ),
          if (concern.autoResolved || concern.escalated) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 6, children: [
              if (concern.autoResolved)
                VoteChainStatusBadge(
                    label: context.l10n.concernAutoBadge,
                    color: AppColors.primaryDisplay),
              if (concern.escalated)
                VoteChainStatusBadge(
                    label: context.l10n.concernEscalatedBadge,
                    color: const Color(0xFFB45309)),
            ]),
          ],
          const SizedBox(height: 4),
          Text(
            [
              context.concernCategory(concern.category),
              if (concern.electionTitle != null) concern.electionTitle!,
              ElectionFormatters.date(concern.createdAt),
            ].join(' • '),
            style:
                textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(concern.description, style: textTheme.bodyMedium),
          if (concern.response != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primaryDisplay.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.concernAnswerTitle,
                    style: textTheme.labelLarge
                        ?.copyWith(color: AppColors.primaryDisplay),
                  ),
                  const SizedBox(height: 4),
                  Text(concern.response!, style: textTheme.bodyMedium),
                  if (audit != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      audit,
                      style: textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (concern.evidence != null) ...[
            const SizedBox(height: AppSpacing.md),
            _ProofPanel(evidence: concern.evidence!),
          ],
          if (concern.status == ConcernStatus.resolved ||
              concern.status == ConcernStatus.rejected) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _reopen(context, ref),
                icon: const Icon(Icons.undo_rounded),
                label: Text(context.l10n.concernNotSatisfied),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The blockchain proof of an automatic answer: totals on both sides and a
/// link to each of the candidate's own votes on the public blockchain.
class _ProofPanel extends StatelessWidget {
  const _ProofPanel({required this.evidence});

  final ConcernEvidence evidence;

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.receiptOpenFailed;
    final opened =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final e = evidence;
    final matches = e.onChainTotal != null && e.onChainTotal == e.databaseTotal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (matches ? AppColors.primaryDisplay : AppColors.outlineVariant)
              .withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(matches ? Icons.verified_rounded : Icons.link_rounded,
                color: AppColors.primaryDisplay, size: 22),
            const SizedBox(width: 8),
            Text(l10n.concernProofTitle, style: textTheme.titleMedium),
          ]),
          const SizedBox(height: 4),
          Text(l10n.concernProofChecked(ElectionFormatters.dateTime(e.checkedAt)),
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary)),
          if (e.onChainTotal != null || e.myChainVotes != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (e.onChainTotal != null)
                    Text(
                        l10n.concernProofChain(
                            '${e.onChainTotal}', '${e.databaseTotal ?? 0}'),
                        style: textTheme.bodyMedium),
                  if (e.onChainTotal != null && e.myChainVotes != null)
                    const SizedBox(height: 4),
                  if (e.myChainVotes != null)
                    Text(
                        l10n.concernProofMine(
                            '${e.myDatabaseVotes ?? 0}', '${e.myChainVotes}'),
                        style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
          if (e.proofs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.concernProofTx, style: textTheme.labelLarge),
            for (final proof in e.proofs)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.6)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ElectionFormatters.truncateHash(proof.txHash),
                          style: textTheme.bodyMedium
                              ?.copyWith(fontFamily: 'monospace'),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (proof.blockNumber != null)
                          Text(
                            l10n.concernProofBlock('${proof.blockNumber}'),
                            style: textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (proof.txUrl != null) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _open(context, proof.txUrl!),
                      child: Text(l10n.concernProofOpen),
                    ),
                  ],
                ]),
              ),
          ],
          if (e.contractUrl != null) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _open(context, e.contractUrl!),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.concernProofContract),
            ),
          ],
          if (e.reportHash.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.concernProofCode(e.reportHash.substring(0, 16)),
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConcernForm extends ConsumerStatefulWidget {
  const _ConcernForm({this.initialElectionId});

  final String? initialElectionId;

  @override
  ConsumerState<_ConcernForm> createState() => _ConcernFormState();
}

class _ConcernFormState extends ConsumerState<_ConcernForm> {
  final _subject = TextEditingController();
  final _description = TextEditingController();
  ConcernCategory _category = ConcernCategory.resultCount;
  String? _electionId;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _electionId = widget.initialElectionId;
  }

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_subject.text.trim().length < 3 ||
        _description.text.trim().length < 10) {
      setState(() => _error = context.l10n.concernTooShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(candidateRemoteDataSourceProvider).createConcern(
            category: _category,
            subject: _subject.text.trim(),
            description: _description.text.trim(),
            electionId: _electionId,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = context.localize(error.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final elections = ref.watch(candidateOverviewProvider).valueOrNull?.elections ??
        const [];

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.concernFormTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              initialValue: _electionId,
              isExpanded: true,
              decoration:
                  InputDecoration(labelText: context.l10n.concernWhichElection),
              items: [
                DropdownMenuItem<String?>(
                    value: null, child: Text(context.l10n.concernNoElection)),
                for (final e in elections)
                  DropdownMenuItem<String?>(
                      value: e.electionId,
                      child: Text(e.title, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (value) => setState(() => _electionId = value),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ConcernCategory>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.l10n.concernAbout),
              items: [
                for (final c in ConcernCategory.values)
                  DropdownMenuItem(
                      value: c, child: Text(context.concernCategory(c))),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _subject,
              maxLength: 120,
              decoration: InputDecoration(labelText: context.l10n.concernSubject),
            ),
            TextField(
              controller: _description,
              maxLength: 2000,
              minLines: 4,
              maxLines: 6,
              decoration:
                  InputDecoration(labelText: context.l10n.concernDescription),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            VoteChainPrimaryButton(
              label: context.l10n.concernSend,
              icon: Icons.send_rounded,
              isLoading: _busy,
              onPressed: _busy ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the concern form from other pages (for example the audit page).
Future<void> showConcernForm(BuildContext context, WidgetRef ref,
    {String? electionId}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surfaceContainerLowest,
    builder: (_) => _ConcernForm(initialElectionId: electionId),
  );
  if (sent == true) {
    ref.invalidate(candidateConcernsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.concernSent)));
    }
  }
}
