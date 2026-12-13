import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../elections/presentation/formatters/election_formatters.dart';
import '../../data/candidate_data.dart';
import '../../domain/candidate_concerns.dart';
import 'candidate_concerns_tab.dart';

/// "Check my result": the independent re-check of a finished election, in plain
/// words, with the full PDF report to download and share.
class CandidateAuditPage extends ConsumerStatefulWidget {
  const CandidateAuditPage({super.key, required this.electionId});

  final String electionId;

  @override
  ConsumerState<CandidateAuditPage> createState() => _CandidateAuditPageState();
}

class _CandidateAuditPageState extends ConsumerState<CandidateAuditPage> {
  String? _downloading;

  Future<void> _download(String extension) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.auditDownloadFailed;
    setState(() => _downloading = extension);
    try {
      final path = await ref
          .read(candidateRemoteDataSourceProvider)
          .downloadAudit(widget.electionId, extension);
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  Future<void> _openPublicRecord(String url) async {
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
    final audit = ref.watch(candidateAuditProvider(widget.electionId));

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: AppBar(title: Text(context.l10n.auditTitle)),
      body: SafeArea(
        child: audit.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryDisplay),
          ),
          error: (_, __) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.auditLoadError, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.md),
                  VoteChainSecondaryButton(
                    label: context.l10n.scanTryAgain,
                    expanded: false,
                    onPressed: () => ref
                        .invalidate(candidateAuditProvider(widget.electionId)),
                  ),
                ],
              ),
            ),
          ),
          data: (report) => _body(context, report),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AuditReport report) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final (title, body, color, icon) = switch (report.verdict) {
      AuditVerdict.verified => (
          l10n.auditVerifiedTitle,
          l10n.auditVerifiedBody,
          AppColors.primaryDisplay,
          Icons.verified_rounded
        ),
      AuditVerdict.review => (
          l10n.auditReviewTitle,
          l10n.auditReviewBody,
          const Color(0xFFB45309),
          Icons.info_rounded
        ),
      AuditVerdict.discrepancy => (
          l10n.auditDiscrepancyTitle,
          l10n.auditDiscrepancyBody,
          AppColors.error,
          Icons.gpp_bad_rounded
        ),
    };

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: textTheme.titleMedium?.copyWith(color: color)),
                    const SizedBox(height: 4),
                    Text(body, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: _Number(l10n.auditVotesCast, '${report.totalVotes}')),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _Number(l10n.auditEligible, '${report.eligibleVoters}')),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _Number(l10n.auditTurnout,
                  ElectionFormatters.percentage(report.turnoutPercent)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.auditResultTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        VoteChainSurfaceCard(
          child: Column(
            children: [
              for (final row in report.tally)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(row.name)),
                      Text(
                        '${row.votes}  (${ElectionFormatters.percentage(row.percentage)})',
                        style: textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.auditChecksTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        VoteChainSurfaceCard(
          child: Column(
            children: [
              for (final finding in report.findings) _FindingRow(finding),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.auditHowTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.auditHowBody,
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: AppSpacing.md),
        VoteChainPrimaryButton(
          label: l10n.auditDownloadPdf,
          icon: Icons.picture_as_pdf_rounded,
          isLoading: _downloading == 'pdf',
          onPressed: _downloading == null ? () => _download('pdf') : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        VoteChainSecondaryButton(
          label: l10n.auditDownloadCsv,
          icon: Icons.table_view_rounded,
          onPressed: _downloading == null ? () => _download('csv') : null,
        ),
        if (report.explorerUrl != null) ...[
          const SizedBox(height: AppSpacing.sm),
          VoteChainSecondaryButton(
            label: l10n.auditOpenPublic,
            icon: Icons.open_in_new_rounded,
            onPressed: () => _openPublicRecord(report.explorerUrl!),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          '${l10n.auditReportCode}: ${report.reportHash.substring(0, report.reportHash.length < 16 ? report.reportHash.length : 16)}',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextButton.icon(
          onPressed: () =>
              showConcernForm(context, ref, electionId: widget.electionId),
          icon: const Icon(Icons.support_agent_rounded),
          label: Text(l10n.auditNotHappy),
        ),
      ],
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return VoteChainSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Text(value, style: textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  const _FindingRow(this.finding);

  final AuditFinding finding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, color) = switch (finding.level) {
      'ok' => (Icons.check_circle_rounded, AppColors.primaryDisplay),
      'fail' => (Icons.cancel_rounded, AppColors.error),
      _ => (Icons.info_rounded, const Color(0xFFB45309)),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(finding.title, style: textTheme.titleSmall),
                Text(finding.text,
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
