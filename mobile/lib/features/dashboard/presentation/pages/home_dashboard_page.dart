// Stitch: home-dashboard.png

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_language_sheet.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../authentication/domain/entities/auth_user.dart';
import '../../../authentication/presentation/auth_routes.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../elections/domain/entities/election.dart';
import '../../../elections/presentation/elections_routes.dart';
import '../../../elections/presentation/providers/election_list_filter.dart';
import '../../../elections/presentation/providers/election_providers.dart';
import '../../../../l10n/l10n.dart';

/// Home dashboard for verified, approved voters — entry point to elections.
class HomeDashboardPage extends ConsumerWidget {
  const HomeDashboardPage({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.homeSignOutTitle),
        content: Text(dialogContext.l10n.homeSignOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.homeSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(authSessionProvider.notifier).clear();
    if (context.mounted) context.go(AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(authSessionProvider);
    final now = ref.watch(clockProvider)();
    final elections = ref.watch(electionsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryDisplay,
          onRefresh: () async {
            ref.invalidate(electionsProvider);
            try {
              await ref.read(electionsProvider.future);
            } catch (_) {
              // Stats fall back to placeholders on error.
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.lg,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _greeting(
                          context.l10n, now, _firstName(context.l10n, user)),
                      style: textTheme.headlineLarge?.copyWith(
                        color: AppColors.primaryDisplay,
                      ),
                    ),
                  ),
                  const LanguageButton(),
                  IconButton(
                    tooltip: context.l10n.homeSignOut,
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.onSurfaceVariant,
                    ),
                    onPressed: () => _confirmSignOut(context, ref),
                  ),
                ],
              ),
              Text(
                user?.verificationStatus == VerificationStatus.verified
                    ? context.l10n.homeVerifiedVoter
                    : context.l10n.homeVoterLabel,
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _IdentityCard(user: user),
              const SizedBox(height: AppSpacing.lg),
              _StatsRow(elections: elections),
              const SizedBox(height: AppSpacing.xl),
              Text(
                context.l10n.homeQuickActions,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _QuickAction(
                icon: AppIcons.search,
                color: AppColors.primaryDisplay,
                label: context.l10n.homeBrowseElections,
                onTap: () => context.go(ElectionsRoutes.list),
              ),
              const SizedBox(height: AppSpacing.md),
              _QuickAction(
                icon: AppIcons.barChart,
                color: AppColors.brandTertiary,
                label: context.l10n.homeElectionResults,
                onTap: () => context.go(
                  ElectionsRoutes.listLocation(
                    filter: ElectionListFilter.ended,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _greeting(AppLocalizations l10n, DateTime now, String name) {
    if (now.hour < 12) return l10n.homeGreetingMorning(name);
    if (now.hour < 17) return l10n.homeGreetingAfternoon(name);
    return l10n.homeGreetingEvening(name);
  }

  static String _firstName(AppLocalizations l10n, AuthUser? user) {
    final name = user?.fullName.trim() ?? '';
    if (name.isEmpty) return l10n.homeVoterFallback;
    return name.split(RegExp(r'\s+')).first;
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final verified = user?.verificationStatus == VerificationStatus.verified;

    return VoteChainSurfaceCard(
      color: AppColors.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VoteChainStatusBadge(
            label: verified
                ? context.l10n.homeBadgeVerified
                : context.l10n.homeBadgePending,
            color: verified ? AppColors.primaryDisplay : AppColors.warning,
            icon: AppIcons.verifiedUser,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            verified
                ? context.l10n.homeIdentityVerifiedTitle
                : context.l10n.homeIdentityReviewTitle,
            style: textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          _CheckRow(label: context.l10n.homeCheckIdentity, done: verified),
          _CheckRow(
            label: context.l10n.homeCheckFace,
            done: user?.faceRegistered ?? false,
          ),
          _CheckRow(
            label: context.l10n.homeCheckEligible,
            done: user?.isApproved ?? false,
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            done ? AppIcons.checkCircle : AppIcons.pending,
            size: AppSpacing.lg - 4,
            color: done ? AppColors.primaryDisplay : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.elections});

  final AsyncValue<List<Election>> elections;

  @override
  Widget build(BuildContext context) {
    final list = elections.valueOrNull;
    String count(bool Function(Election) test) =>
        list == null ? '–' : list.where(test).length.toString();

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: AppIcons.howToVote,
            color: AppColors.primaryDisplay,
            value: count((e) => e.phase == ElectionPhase.active),
            label: context.l10n.homeStatActive,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: _StatTile(
            icon: AppIcons.event,
            color: AppColors.onSecondaryContainer,
            value: count((e) => e.phase == ElectionPhase.upcoming),
            label: context.l10n.homeStatUpcoming,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: _StatTile(
            icon: AppIcons.receiptLong,
            color: AppColors.tertiaryContainer,
            value: count((e) => e.hasVoted),
            label: context.l10n.homeStatVoted,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: textTheme.headlineMedium),
          Text(label, style: textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VoteChainSurfaceCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: AppSpacing.xxl,
                  height: AppSpacing.xxl,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Icon(AppIcons.chevronRight),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
