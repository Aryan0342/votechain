// Stitch: vote-receipt.png

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// Digital Vote Receipt — proof that the ballot was recorded on the
/// tamper-evident VoteChain ledger (SHA-256 hash chain).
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
      appBar: const VoteChainAppBar(showBack: true, centerTitle: 'Receipt'),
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
            label: 'Back to Elections',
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

  Future<void> _copyHash(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: receipt.receiptHash));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Receipt hash copied to clipboard')),
      );
  }

  Future<void> _copyLink(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Etherscan link copied to clipboard')),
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
          'Voting Receipt',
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
                'Recorded on the VoteChain ledger',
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
                                'RECEIPT ISSUER',
                                style: textTheme.labelMedium?.copyWith(
                                  letterSpacing: 1.5,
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
                        const VoteChainStatusBadge(
                          label: 'Confirmed',
                          color: AppColors.primaryDisplay,
                          icon: AppIcons.checkCircleFilled,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ReceiptField(
                      label: 'Election',
                      child: Text(
                        receipt.electionTitle,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    _ReceiptField(
                      label: 'Candidate',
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
                            label: 'Receipt No.',
                            child: Text(
                              '#${receipt.sequence}',
                              style: textTheme.titleMedium,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _ReceiptField(
                            label: 'Cast At',
                            child: Text(
                              ElectionFormatters.dateTime(receipt.castAt),
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _ReceiptField(
                      label: 'Receipt Hash (SHA-256)',
                      child: Container(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.sm + AppSpacing.xs,
                          top: AppSpacing.xs,
                          bottom: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: AppRadius.defaultBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                receipt.receiptHash,
                                style: hashStyle,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Copy receipt hash',
                              icon: const Icon(
                                AppIcons.contentCopy,
                                color: AppColors.primaryDisplay,
                                size: AppSpacing.lg - 4,
                              ),
                              onPressed: () => _copyHash(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (receipt.txHash != null)
                      _ReceiptField(
                        label: 'Ethereum Transaction (Sepolia)',
                        child: Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                receipt.txHash!,
                                style: hashStyle,
                              ),
                            ),
                            if (receipt.explorerUrl != null)
                              IconButton(
                                tooltip: 'Copy Etherscan link',
                                icon: const Icon(
                                  AppIcons.link,
                                  color: AppColors.primaryDisplay,
                                  size: AppSpacing.lg - 4,
                                ),
                                onPressed: () =>
                                    _copyLink(context, receipt.explorerUrl!),
                              ),
                          ],
                        ),
                      ),
                    _ReceiptField(
                      label: 'Previous Hash',
                      child: Text(
                        ElectionFormatters.truncateHash(receipt.previousHash),
                        style: hashStyle.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    _ReceiptField(
                      label: 'Receipt ID',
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
                'Each receipt hash is chained to the previous one, forming a '
                'tamper-evident vote ledger. Keep this hash to verify your '
                'vote was counted.',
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
                  letterSpacing: 1,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          child,
        ],
      ),
    );
  }
}
