// Stitch: Forgot Password (8032ec75)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_scroll_form.dart';
import '../../../../shared/widgets/votechain_success_banner.dart';
import '../../../../shared/widgets/votechain_text_button.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../auth_routes.dart';
import '../providers/auth_controllers.dart';
import '../../../../l10n/l10n.dart';

/// Forgot password — mock reset link flow.
class ForgotPasswordPage extends ConsumerWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final controller = ref.read(forgotPasswordControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBrand: true,
        showBack: true,
        onBack: () => context.go(AuthRoutes.login),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            VoteChainScrollForm(
              wrapInSafeArea: false,
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainer,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 34,
                      color: AppColors.primaryDisplay,
                    ),
                  ),
                  const SizedBox(height: 28),
                  VoteChainPageHeader(
                    title: context.l10n.forgotTitle,
                    subtitle: context.l10n.forgotSubtitle,
                    maxSubtitleWidth: 330,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  VoteChainFormErrorBlock(message: state.errorMessage),
                  VoteChainTextField(
                    label: context.l10n.identifierLabel,
                    hint: context.l10n.forgotHint,
                    icon: AppIcons.mail,
                    onChanged: controller.setIdentifier,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPrimaryButton(
                    label: context.l10n.sendResetLink,
                    icon: AppIcons.send,
                    isLoading: state.isSubmitting,
                    loadingLabel: context.l10n.sendingLabel,
                    // There is no reset service yet: say so up front instead
                    // of letting the voter press and then fail.
                    onPressed: null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.forgotUnavailable,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  VoteChainTextButton(
                    label: context.l10n.backToLogin,
                    expanded: true,
                    onPressed: () => context.go(AuthRoutes.login),
                  ),
                ],
              ),
            ),
            if (state.success)
              Positioned(
                left: AppSpacing.screenHorizontal,
                right: AppSpacing.screenHorizontal,
                bottom: AppSpacing.lg,
                child: VoteChainSuccessBanner(
                  message: context.l10n.resetLinkSent,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
