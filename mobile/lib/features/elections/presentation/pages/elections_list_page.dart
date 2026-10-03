// Stitch: available-elections.png

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_state_views.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/election.dart';
import '../elections_routes.dart';
import '../providers/election_list_filter.dart';
import '../providers/election_providers.dart';
import '../widgets/election_card.dart';
import '../../../../l10n/l10n.dart';

/// Available Elections — searchable, filterable list for verified voters.
class ElectionsListPage extends ConsumerWidget {
  const ElectionsListPage({
    super.key,
    this.initialFilter = ElectionListFilter.all,
  });

  final ElectionListFilter initialFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final query = ref.watch(electionListQueryProvider(initialFilter));
    final queryController =
        ref.read(electionListQueryProvider(initialFilter).notifier);
    final elections = ref.watch(filteredElectionsProvider(initialFilter));
    final now = ref.watch(clockProvider)();

    Future<void> refresh() async {
      ref.invalidate(electionsProvider);
      try {
        await ref.read(electionsProvider.future);
      } catch (_) {
        // Error state is rendered from the provider.
      }
    }

    return Scaffold(
      appBar: VoteChainAppBar(
          showBack: true, centerTitle: context.l10n.electionsTitle),
      body: RefreshIndicator(
        color: AppColors.primaryDisplay,
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
                AppSpacing.screenHorizontal,
                AppSpacing.md,
              ),
              sliver: SliverList.list(
                children: [
                  Text(context.l10n.electionsAvailable,
                      style: textTheme.displayMedium),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    onChanged: queryController.setSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: context.l10n.electionsSearchHint,
                      prefixIcon: Icon(AppIcons.search),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _FilterChips(
                    selected: query.filter,
                    onSelected: queryController.setFilter,
                  ),
                ],
              ),
            ),
            ...elections.when(
              loading: () => const [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: VoteChainLoadingView(),
                ),
              ],
              error: (error, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: VoteChainMessageView.error(
                    message: error.toString(),
                    onAction: () => ref.invalidate(electionsProvider),
                  ),
                ),
              ],
              data: (items) => items.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: VoteChainMessageView(
                          title: context.l10n.electionsEmptyTitle,
                          message: query.search.isNotEmpty ||
                                  query.filter != ElectionListFilter.all
                              ? context.l10n.electionsEmptyFiltered
                              : context.l10n.electionsEmptyNone,
                          icon: AppIcons.ballot,
                          iconColor: AppColors.textSecondary,
                        ),
                      ),
                    ]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.sm,
                          AppSpacing.screenHorizontal,
                          AppSpacing.xl,
                        ),
                        sliver: SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSpacing.lg),
                          itemBuilder: (context, index) =>
                              _buildCard(context, items[index], now),
                        ),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, Election election, DateTime now) {
    return ElectionCard(
      key: ValueKey(election.id),
      election: election,
      now: now,
      onOpenDetails: () => context.go(ElectionsRoutes.details(election.id)),
      onViewReceipt: () => context.go(ElectionsRoutes.receipt(election.id)),
      onViewResults: () => context.go(ElectionsRoutes.results(election.id)),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final ElectionListFilter selected;
  final ValueChanged<ElectionListFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in ElectionListFilter.values) ...[
            ChoiceChip(
              label: Text(filter.label(context.l10n)),
              selected: filter == selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(filter),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.pillBorder,
              ),
              side: BorderSide(
                color: filter == selected
                    ? AppColors.primaryDisplay
                    : AppColors.outlineVariant,
              ),
              selectedColor: AppColors.primaryDisplay,
              backgroundColor: AppColors.surfaceContainerLow,
              labelStyle: textTheme.labelLarge?.copyWith(
                color: filter == selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurface,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
