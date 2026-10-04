// Stitch: home-dashboard.png

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_content_text.dart';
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
import '../../../elections/presentation/formatters/election_formatters.dart';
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
                // The buttons line up with the first line of the greeting, also
                // when the greeting wraps onto two lines.
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Greeting(
                      template: _greeting(context.l10n, now, _nameMark),
                      name: _firstName(context.l10n, user),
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
              const SizedBox(height: AppSpacing.md),
              _StatsRow(elections: elections),
              const SizedBox(height: AppSpacing.xl),
              _LiveElections(elections: elections, now: now),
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

  /// Stands in for the name while the greeting is built, so the name can be
  /// styled on its own.
  static const _nameMark = '\u{FFFC}';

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
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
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

  static void _open(BuildContext context, ElectionListFilter filter) =>
      context.go(ElectionsRoutes.listLocation(filter: filter));

  @override
  Widget build(BuildContext context) {
    final list = elections.valueOrNull;
    String count(bool Function(Election) test) =>
        list == null ? '–' : list.where(test).length.toString();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              icon: AppIcons.howToVote,
              color: AppColors.primaryDisplay,
              value: count((e) => e.phase == ElectionPhase.active),
              label: context.l10n.homeStatActive,
              onTap: () => _open(context, ElectionListFilter.active),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: _StatTile(
              icon: AppIcons.event,
              color: AppColors.onSecondaryContainer,
              value: count((e) => e.phase == ElectionPhase.upcoming),
              label: context.l10n.homeStatUpcoming,
              onTap: () => _open(context, ElectionListFilter.upcoming),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: _StatTile(
              icon: AppIcons.receiptLong,
              color: AppColors.tertiaryContainer,
              value: count((e) => e.hasVoted),
              label: context.l10n.homeStatVoted,
              onTap: () => _open(context, ElectionListFilter.voted),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.md,
            ),
            child: Column(
              children: [
                Icon(icon, color: color),
                const SizedBox(height: AppSpacing.sm),
                Text(value, style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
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

/// "Good evening, Usman": the name stays in the Latin face (and keeps normal
/// line spacing) when it is English, even on an Urdu screen.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.template, required this.name});

  final String template;
  final String name;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.headlineLarge?.copyWith(
          color: AppColors.primaryDisplay,
        );
    final parts = template.split(HomeDashboardPage._nameMark);
    if (parts.length != 2) return Text(template, style: base);

    final nameStyle = contentStyle(context, name, base)?.copyWith(
      fontWeight: FontWeight.w700,
    );
    // Keeps the name together as one left-to-right unit inside Urdu text.
    final lri = String.fromCharCode(0x2066);
    final pdi = String.fromCharCode(0x2069);

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: parts[0]),
          TextSpan(
            text: hasUrduScript(name) ? name : '$lri$name$pdi',
            style: nameStyle,
          ),
          TextSpan(text: parts[1]),
        ],
      ),
    );
  }
}

/// "Live Elections Right Now": every election open for voting, each as a card
/// with a blinking LIVE mark. Elections the voter can still vote in come first.
class _LiveElections extends StatelessWidget {
  const _LiveElections({required this.elections, required this.now});

  final AsyncValue<List<Election>> elections;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final list = elections.valueOrNull;
    if (list == null) return const SizedBox.shrink();

    final live = list.where((e) => e.phase == ElectionPhase.active).toList()
      ..sort((a, b) => (a.hasVoted ? 1 : 0).compareTo(b.hasVoted ? 1 : 0));
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _LiveDot(),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.homeLiveTitle,
                style: textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (live.isEmpty)
          VoteChainSurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Icon(AppIcons.event, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    context.l10n.homeNoActive,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final election in live) ...[
            _LiveElectionCard(election: election, now: now),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}

class _LiveElectionCard extends StatelessWidget {
  const _LiveElectionCard({required this.election, required this.now});

  final Election election;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final voted = election.hasVoted;

    return VoteChainSurfaceCard(
      color: AppColors.primaryDisplay.withValues(alpha: 0.06),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.go(ElectionsRoutes.details(election.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _LiveBadge(label: context.l10n.homeLiveBadge),
                    const Spacer(),
                    if (voted)
                      VoteChainStatusBadge(
                        label: context.l10n.homeLiveVoted,
                        color: AppColors.brandSecondary,
                        icon: AppIcons.checkCircle,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ContentText(
                  election.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  ElectionFormatters.timing(context.l10n, election, now),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        voted
                            ? context.l10n.homeViewActive
                            : context.l10n.homeLiveVoteNow,
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.primaryDisplay,
                        ),
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronRight,
                      color: AppColors.primaryDisplay,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulses between faint and full. Stays still when the phone asks for reduced
/// motion (and in tests, which would otherwise never settle).
class _Pulse extends StatefulWidget {
  const _Pulse({required this.builder});

  final Widget Function(BuildContext context, double value) builder;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => widget.builder(
          context,
          Curves.easeInOut.transform(_controller.value),
        ),
      );
}

class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    return _Pulse(
      builder: (context, t) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.primaryDisplay,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDisplay.withValues(alpha: 0.6 * t),
              blurRadius: 10 * t,
              spreadRadius: 3 * t,
            ),
          ],
        ),
      ),
    );
  }
}

/// A red-hot "LIVE" mark: a blinking dot and label.
class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.primaryDisplay;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Pulse(
            builder: (context, t) => Opacity(
              opacity: 0.35 + 0.65 * t,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          _Pulse(
            builder: (context, t) => Opacity(
              opacity: 0.55 + 0.45 * t,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
