// Stitch: vote-receipt.png

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/widgets/votechain_content_text.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../shared/widgets/votechain_text_button.dart';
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
class VoteReceiptPage extends ConsumerStatefulWidget {
  const VoteReceiptPage({
    super.key,
    required this.electionId,
    this.initialReceipt,
  });

  final String electionId;

  /// Receipt returned by the cast-vote call; fetched when absent.
  final VoteReceipt? initialReceipt;

  @override
  ConsumerState<VoteReceiptPage> createState() => _VoteReceiptPageState();
}

class _VoteReceiptPageState extends ConsumerState<VoteReceiptPage> {
  /// While the vote is still being written to the blockchain the receipt is
  /// re-fetched every few seconds, so the transaction link appears by itself.
  static const _refreshEvery = Duration(seconds: 8);
  static const _maxRefreshes = 45;

  late VoteReceipt? _receipt = widget.initialReceipt;
  Timer? _timer;
  int _refreshes = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_refreshEvery, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final current = _receipt ??
        ref.read(voteReceiptProvider(widget.electionId)).valueOrNull;
    if (current == null) return;

    if (current.txHash != null || ++_refreshes > _maxRefreshes) {
      _timer?.cancel();
      return;
    }

    try {
      final latest = await ref
          .read(electionRepositoryProvider)
          .getMyReceipt(widget.electionId);
      if (mounted) setState(() => _receipt = latest);
    } catch (_) {
      // A missed refresh is fine; the next one tries again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt != null
        ? AsyncValue.data(_receipt!)
        : ref.watch(voteReceiptProvider(widget.electionId));

    return Scaffold(
      appBar: VoteChainAppBar(
          showBack: true, centerTitle: context.l10n.receiptTitle),
      body: receipt.when(
        loading: () => const VoteChainLoadingView(),
        error: (error, _) => VoteChainMessageView.error(
          message: error.toString(),
          onAction: () =>
              ref.invalidate(voteReceiptProvider(widget.electionId)),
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

  /// A plain-text copy of the receipt, for keeping or sending.
  Future<void> _copyReceipt(BuildContext context) async {
    final party = receipt.candidateParty;
    final lines = [
      'VoteChain',
      receipt.electionTitle,
      party == null
          ? receipt.candidateName
          : '${receipt.candidateName} · $party',
      '#${receipt.sequence} · ${ElectionFormatters.dateTime(receipt.castAt)}',
      if (receipt.txHash != null) receipt.txHash!,
      if (receipt.explorerUrl != null) receipt.explorerUrl!,
      receipt.receiptId,
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.receiptCopied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hashStyle = context.appTypography.transactionHash.copyWith(
      color: AppColors.onSurface,
    );
    final party = receipt.candidateParty;

    final onChain = receipt.txHash != null;
    final statusColor = onChain ? AppColors.primaryDisplay : AppColors.warning;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.xl,
      ),
      children: [
        // The first thing a voter must see: it worked.
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor.withValues(alpha: 0.12),
              border: Border.all(color: statusColor.withValues(alpha: 0.5)),
            ),
            child: Icon(
              onChain
                  ? AppIcons.checkCircleFilled
                  : Icons.hourglass_top_rounded,
              size: 36,
              color: statusColor,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          onChain ? context.l10n.receiptHeading : context.l10n.receiptPending,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          onChain ? context.l10n.receiptOnChain : context.l10n.receiptOnLedger,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'VOTECHAIN',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: context.tracking(1.5),
                        ),
                      ),
                    ),
                    VoteChainStatusBadge(
                      label: onChain
                          ? context.l10n.receiptConfirmed
                          : context.l10n.receiptPending,
                      color: statusColor,
                      icon: onChain
                          ? AppIcons.checkCircleFilled
                          : Icons.hourglass_top_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _ReceiptField(
                  label: context.l10n.receiptElection,
                  child: ContentText(
                    receipt.electionTitle,
                    style: textTheme.titleLarge,
                  ),
                ),
                _ReceiptField(
                  label: context.l10n.receiptCandidate,
                  child: ContentText(
                    party == null
                        ? receipt.candidateName
                        : '${receipt.candidateName} · $party',
                    style: textTheme.titleLarge,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _ReceiptField(
                        label: context.l10n.receiptNumber,
                        isLast: true,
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
                        isLast: true,
                        child: Text(
                          ElectionFormatters.dateTime(receipt.castAt),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ],
                ),
                if (receipt.explorerUrl != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  VoteChainTextButton(
                    label: context.l10n.receiptVerify,
                    icon: AppIcons.link,
                    expanded: true,
                    onPressed: () => _openExplorer(
                      context,
                      receipt.explorerUrl!,
                    ),
                  ),
                ],
                // Hash and ids are for people who want proof; the rest of the
                // voters need not read them. The transparent Material lets the
                // tile's ink splash show above the card's background.
                Material(
                  type: MaterialType.transparency,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(
                        bottom: AppSpacing.sm,
                      ),
                      iconColor: AppColors.onSurfaceVariant,
                      collapsedIconColor: AppColors.onSurfaceVariant,
                      title: Text(
                        context.l10n.receiptDetails,
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      expandedAlignment: Alignment.centerLeft,
                      children: [
                        if (receipt.txHash != null)
                          _ReceiptField(
                            label: context.l10n.receiptTransaction,
                            child: Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    receipt.txHash!,
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.left,
                                    style: hashStyle,
                                  ),
                                ),
                                if (receipt.explorerUrl != null)
                                  IconButton(
                                    tooltip: context.l10n.receiptCopyLink,
                                    icon: const Icon(
                                      AppIcons.contentCopy,
                                      color: AppColors.primaryDisplay,
                                      size: 20,
                                    ),
                                    onPressed: () => _copyLink(
                                      context,
                                      receipt.explorerUrl!,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        _ReceiptField(
                          label: context.l10n.receiptId,
                          isLast: true,
                          child: SelectableText(
                            receipt.receiptId,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.left,
                            style: hashStyle.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: TextButton.icon(
            onPressed: () => _copyReceipt(context),
            icon: const Icon(AppIcons.contentCopy, size: 20),
            label: Text(context.l10n.receiptCopy),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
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
