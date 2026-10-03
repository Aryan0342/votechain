// Stitch: vote-receipt.png

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_theme_extensions.dart';
import '../../domain/entities/vote_receipt.dart';
import '../elections_routes.dart';
import '../formatters/election_formatters.dart';
import '../providers/election_providers.dart';
import '../widgets/election_bottom_bar.dart';
import '../../../../l10n/l10n.dart';
import '../../../../theme/app_typography.dart';

/// Digital Vote Receipt — proof that the ballot was recorded on the
/// VoteChain ledger, with a link to verify the Ethereum transaction.
class VoteReceiptPage extends ConsumerWidget {
  const VoteReceiptPage({
    super.key,
    required this.electionId,
    this.initialReceipt,
  });

  final String electionId;

  /// Receipt returned by the cast-vote call; fetched when absent.
  final VoteReceipt? initialReceipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipt = initialReceipt != null
        ? AsyncValue.data(initialReceipt!)
        : ref.watch(voteReceiptProvider(electionId));

    return Scaffold(
      appBar: VoteChainAppBar(
          showBack: true, centerTitle: context.l10n.receiptTitle),
      body: receipt.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () => ref.invalidate(voteReceiptProvider(electionId)),
        ),
        data: (data) => _ReceiptBody(receipt: data),
      ),
      bottomNavigationBar: ElectionBottomBar(
        children: [
          VoteChainPrimaryButton(
            label: context.l10n.receiptBack,
            onPressed: () => context.go(ElectionsRoutes.list),
          ),
        ],
      ),
    );
  }
}

class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.receipt});

  final VoteReceipt receipt;

  Future<void> _openExplorer(BuildContext context, String link) async {
    final opened = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    );
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.receiptOpenFailed)),
      );
  }

  Future<void> _copyLink(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.receiptLinkCopied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hashStyle = context.appTypography.transactionHash.copyWith(
      color: AppColors.onSurface,
    );
    final party = receipt.candidateParty;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xl,
      ),
      children: [
        Text(
          context.l10n.receiptHeading,
          textAlign: TextAlign.center,
          style: textTheme.displayMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: const BoxDecoration(
                color: AppColors.primaryDisplay,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                receipt.txHash != null
                    ? context.l10n.receiptOnChain
                    : context.l10n.receiptOnLedger,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: context.appElevation.navActiveGlow
                .map((shadow) => shadow.copyWith(
                      color: shadow.color.withValues(alpha: 0.12),
                    ))
                .toList(),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: AppSpacing.xs, color: AppColors.primaryDisplay),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.receiptIssuer.toUpperCase(),
                                style: textTheme.labelMedium?.copyWith(
                                  letterSpacing: context.tracking(1.5),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'VOTECHAIN',
                                style: textTheme.headlineMedium?.copyWith(
                                  color: AppColors.primaryDisplay,
                                ),
                              ),
                            ],
                          ),
                        ),
                        VoteChainStatusBadge(
                          label: context.l10n.receiptConfirmed,
                          color: AppColors.primaryDisplay,
                          icon: AppIcons.checkCircleFilled,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ReceiptField(
                      label: context.l10n.receiptElection,
                      child: Text(
                        receipt.electionTitle,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    _ReceiptField(
                      label: context.l10n.receiptCandidate,
                      child: Text(
                        party == null
                            ? receipt.candidateName
                            : '${receipt.candidateName} · $party',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _ReceiptField(
                            label: context.l10n.receiptNumber,
                            child: Text(
                              '#${receipt.sequence}',
                              style: textTheme.titleMedium,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _ReceiptField(
                            label: context.l10n.receiptCastAt,
                            child: Text(
                              ElectionFormatters.dateTime(receipt.castAt),
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (receipt.txHash != null)
                      _ReceiptField(
                        label: context.l10n.receiptTransaction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    receipt.txHash!,
                                    style: hashStyle,
                                  ),
                                ),
                                if (receipt.explorerUrl != null)
                                  IconButton(
                                    tooltip: context.l10n.receiptCopyLink,
                                    icon: const Icon(
                                      AppIcons.contentCopy,
                                      color: AppColors.primaryDisplay,
                                      size: AppSpacing.lg - 4,
                                    ),
                                    onPressed: () => _copyLink(
                                      context,
                                      receipt.explorerUrl!,
                                    ),
                                  ),
                              ],
                            ),
                            if (receipt.explorerUrl != null)
                              TextButton.icon(
                                onPressed: () => _openExplorer(
                                  context,
                                  receipt.explorerUrl!,
                                ),
                                icon: const Icon(
                                  AppIcons.link,
                                  color: AppColors.primaryDisplay,
                                  size: AppSpacing.lg - 4,
                                ),
                                label: Text(context.l10n.receiptVerify),
                              ),
                          ],
                        ),
                      ),
                    _ReceiptField(
                      label: context.l10n.receiptId,
                      isLast: true,
                      child: Text(
                        receipt.receiptId,
                        style: hashStyle.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              AppIcons.link,
              size: AppSpacing.md + 2,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.receiptFooter,
                style: textTheme.labelMedium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReceiptField extends StatelessWidget {
  const _ReceiptField({
    required this.label,
    required this.child,
    this.isLast = false,
  });

  final String label;
  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: context.tracking(1),
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          child,
        ],
      ),
    );
  }
}
