import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/error_messages.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_info_banner.dart';
import '../../../../shared/widgets/votechain_initials_avatar.dart';
import '../../../../shared/widgets/votechain_language_sheet.dart';
import '../../../../shared/widgets/votechain_password_field.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../shared/widgets/votechain_status_badge.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../authentication/domain/failures/auth_failure.dart';
import '../../../authentication/presentation/auth_routes.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../elections/domain/entities/election.dart';
import '../../../elections/presentation/formatters/election_formatters.dart';
import '../../../elections/presentation/widgets/candidate_symbol_tile.dart';
import '../../data/candidate_data.dart';
import '../../domain/candidate_overview.dart';
import '../candidate_routes.dart';
import 'candidate_concerns_tab.dart';

/// Home of a signed-in candidate: how they stand in each election they are on,
/// and their own profile. Candidates do not vote, so there is no ballot here.
class CandidateHomePage extends ConsumerStatefulWidget {
  const CandidateHomePage({super.key});

  @override
  ConsumerState<CandidateHomePage> createState() => _CandidateHomePageState();
}

class _CandidateHomePageState extends ConsumerState<CandidateHomePage> {
  int _tab = 0;
  bool _badgeCleared = false;

  Future<void> _signOut() async {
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
    if (mounted) context.go(AuthRoutes.landing);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final concerns = ref.watch(candidateConcernsProvider).valueOrNull;
    final unread = _badgeCleared || concerns == null
        ? 0
        : concerns.where((c) => c.unread).length;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            _ElectionsTab(onSignOut: _signOut),
            const CandidateConcernsTab(),
            _ProfileTab(onSignOut: _signOut),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surfaceContainerLow,
        indicatorColor: AppColors.primaryDisplay.withValues(alpha: 0.18),
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() {
            _tab = value;
            if (value == 1) _badgeCleared = true;
          });
          if (value == 1) {
            ref.read(candidateRemoteDataSourceProvider).markConcernsRead();
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.how_to_vote_outlined),
            selectedIcon: const Icon(Icons.how_to_vote_rounded),
            label: l10n.candTabElections,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.support_agent_outlined),
            ),
            selectedIcon: const Icon(Icons.support_agent_rounded),
            label: l10n.candTabConcerns,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.candTabProfile,
          ),
        ],
      ),
    );
  }
}

/// A page-level error with a retry, shown when the overview cannot load.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 44, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.candLoadError,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            VoteChainSecondaryButton(
              label: context.l10n.scanTryAgain,
              expanded: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.name, required this.onSignOut});

  final String name;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.candHello(name),
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.candRole,
                style: textTheme.labelLarge
                    ?.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const LanguageButton(),
        IconButton(
          tooltip: context.l10n.homeSignOut,
          icon: const Icon(Icons.logout_rounded,
              color: AppColors.onSurfaceVariant),
          onPressed: onSignOut,
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.profile, this.size = 56});

  final CandidateProfileData profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (CandidateSymbolTile.hasImage(profile.symbolImage)) {
      return CandidateSymbolTile(
        dataUri: profile.symbolImage,
        size: size,
        semanticLabel: profile.symbol,
      );
    }
    return VoteChainInitialsAvatar(initials: profile.initials, size: size);
  }
}

// ── Elections tab ───────────────────────────────────────────────────────────

class _ElectionsTab extends ConsumerWidget {
  const _ElectionsTab({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(candidateOverviewProvider);

    return overview.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDisplay),
      ),
      error: (_, __) => _LoadError(
        onRetry: () => ref.invalidate(candidateOverviewProvider),
      ),
      data: (data) => RefreshIndicator(
        color: AppColors.primaryDisplay,
        onRefresh: () async {
          ref.invalidate(candidateOverviewProvider);
          try {
            await ref.read(candidateOverviewProvider.future);
          } catch (_) {
            // The error view takes over.
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          children: [
            _TopBar(
              name: data.profile.name.trim().split(RegExp(r'\s+')).first,
              onSignOut: onSignOut,
            ),
            const SizedBox(height: AppSpacing.lg),
            _ProfileSummary(profile: data.profile),
            if (data.elections.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _HistorySummary(elections: data.elections),
            ],
            const SizedBox(height: AppSpacing.xl),
            Text(
              context.l10n.candTabElections,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            if (data.elections.isEmpty)
              _EmptyElections()
            else
              for (final entry in data.elections) ...[
                _ElectionCard(entry: entry),
                const SizedBox(height: AppSpacing.md),
              ],
          ],
        ),
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile});

  final CandidateProfileData profile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      color: AppColors.surfaceContainerLow,
      child: Row(
        children: [
          _Avatar(profile: profile, size: 60),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  (profile.party?.isNotEmpty ?? false)
                      ? profile.party!
                      : context.l10n.candIndependent,
                  style: textTheme.bodyMedium
                      ?.copyWith(color: AppColors.onSurfaceVariant),
                ),
                if (profile.symbol?.isNotEmpty ?? false)
                  Text(
                    '${context.l10n.candSymbol}: ${profile.symbol}',
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Totals over every election the candidate has stood in.
class _HistorySummary extends StatelessWidget {
  const _HistorySummary({required this.elections});

  final List<CandidateElectionEntry> elections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finished = elections.where((e) => e.resultsVisible);
    final won = finished.where((e) => e.won ?? false).length;
    final votes = finished.fold<int>(0, (sum, e) => sum + (e.votes ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.candHistoryTitle,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _Stat(
                  label: l10n.candHistoryContested,
                  value: '${elections.length}'),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _Stat(label: l10n.candHistoryWon, value: '$won')),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _Stat(label: l10n.candHistoryVotes, value: '$votes'),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyElections extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      child: Column(
        children: [
          const Icon(Icons.ballot_outlined,
              size: 40, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.candNoElectionsTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.candNoElectionsBody,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  const _ElectionCard({required this.entry});

  final CandidateElectionEntry entry;

  Color get _phaseColor => switch (entry.phase) {
        ElectionPhase.active => AppColors.primaryDisplay,
        ElectionPhase.upcoming => AppColors.brandTertiary,
        ElectionPhase.ended || ElectionPhase.closed =>
          AppColors.onSurfaceVariant,
      };

  String _timing(BuildContext context) {
    final l10n = context.l10n;
    return switch (entry.phase) {
      ElectionPhase.upcoming =>
        l10n.candStarts(ElectionFormatters.dateTime(entry.startDate)),
      ElectionPhase.active =>
        l10n.candEnds(ElectionFormatters.dateTime(entry.endDate)),
      ElectionPhase.ended || ElectionPhase.closed =>
        l10n.candEnded(ElectionFormatters.dateTime(entry.endDate)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return VoteChainSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(entry.title, style: textTheme.titleMedium),
              ),
              const SizedBox(width: AppSpacing.sm),
              VoteChainStatusBadge(
                label: ElectionFormatters.phaseLabel(l10n, entry.phase),
                color: _phaseColor,
                showDot: entry.phase == ElectionPhase.active,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _timing(context),
            style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!entry.resultsVisible)
            VoteChainInfoBanner(message: l10n.candResultsLater)
          else ...[
            if (entry.won ?? false) ...[
              _WonBanner(text: l10n.candWon),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: l10n.candStatVotes,
                    value: '${entry.votes ?? 0}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _Stat(
                    label: l10n.candStatShare,
                    value: ElectionFormatters.percentage(
                      entry.percentage ?? 0,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _Stat(
                    label: l10n.candStatPosition,
                    value: l10n.candPositionOf(
                      entry.rank ?? entry.candidatesCount,
                      entry.candidatesCount,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.candTotalVotes(entry.totalVotes ?? 0),
              style:
                  textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            VoteChainSecondaryButton(
              label: l10n.candFullResults,
              icon: Icons.bar_chart_rounded,
              onPressed: () =>
                  context.push(CandidateRoutes.results(entry.electionId)),
            ),
            const SizedBox(height: AppSpacing.sm),
            VoteChainPrimaryButton(
              label: l10n.candCheckResult,
              icon: Icons.verified_user_rounded,
              onPressed: () =>
                  context.push(CandidateRoutes.audit(entry.electionId)),
            ),
          ],
        ],
      ),
    );
  }
}

class _WonBanner extends StatelessWidget {
  const _WonBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryDisplay.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(
          color: AppColors.primaryDisplay.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events_rounded,
              color: AppColors.primaryDisplay),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.primaryDisplay,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Profile tab ─────────────────────────────────────────────────────────────

class _ProfileTab extends ConsumerStatefulWidget {
  const _ProfileTab({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  ConsumerState<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<_ProfileTab> {
  final _manifesto = TextEditingController();
  String? _loadedFor;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _manifesto.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(candidateRemoteDataSourceProvider)
          .updateManifesto(_manifesto.text.trim());
      ref.invalidate(candidateOverviewProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.candSaved)));
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePassword() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (changed == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.candPasswordChanged)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(candidateOverviewProvider);
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return overview.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDisplay),
      ),
      error: (_, __) =>
          _LoadError(onRetry: () => ref.invalidate(candidateOverviewProvider)),
      data: (data) {
        // Fill the box once per profile; later refreshes must not erase typing.
        if (_loadedFor != data.profile.id) {
          _loadedFor = data.profile.id;
          _manifesto.text = data.profile.manifesto ?? '';
        }

        return ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          children: [
            _TopBar(
              name: data.profile.name.trim().split(RegExp(r'\s+')).first,
              onSignOut: widget.onSignOut,
            ),
            const SizedBox(height: AppSpacing.lg),
            _ProfileSummary(profile: data.profile),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.candNameNote,
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.candManifesto,
              style: textTheme.titleMedium
                  ?.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            TextField(
              controller: _manifesto,
              maxLines: 8,
              minLines: 5,
              maxLength: 2000,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(hintText: l10n.candManifestoHint),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 4),
            Text(
              l10n.candManifestoNote,
              style: textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.localize(_error!),
                style: textTheme.bodySmall?.copyWith(color: AppColors.errorText),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            VoteChainPrimaryButton(
              label: l10n.commonSave,
              isLoading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: AppSpacing.xl),
            VoteChainSecondaryButton(
              label: l10n.candChangePassword,
              icon: Icons.lock_reset_rounded,
              onPressed: _changePassword,
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            TextButton.icon(
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.homeSignOut),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onSurfaceVariant,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_next.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(candidateRemoteDataSourceProvider).changePassword(
            currentPassword: _current.text,
            newPassword: _next.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      title: Text(l10n.candChangePassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VoteChainPasswordField(
              label: l10n.candCurrentPassword,
              hint: l10n.passwordHint,
              controller: _current,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            VoteChainPasswordField(
              label: l10n.candNewPassword,
              hint: l10n.passwordHint,
              controller: _next,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.localize(_error!),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.errorText),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }
}
