// Stitch: VoteChain Login (e2cca143)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_inline_link.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_password_field.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/verification_restore_navigation.dart';
import '../auth_routes.dart';
import '../providers/auth_controllers.dart';
import '../../../../l10n/l10n.dart';

/// Login screen — authenticates against the VoteChain backend API.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.lg,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      // Drawn in code (same badge as the splash), so it is there
                      // offline and there is no image to wait for.
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceContainer,
                          border: Border.all(
                            color:
                                AppColors.primaryDisplay.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          AppIcons.shield,
                          size: 34,
                          color: AppColors.primaryDisplay,
                        ),
                      ),
                      const SizedBox(height: 28),
                      VoteChainPageHeader(
                        title: context.l10n.loginTitle,
                        subtitle: context.l10n.loginSubtitle,
                        maxSubtitleWidth: double.infinity,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      VoteChainFormErrorBlock(message: state.generalError),
                      VoteChainTextField(
                        label: context.l10n.identifierLabel,
                        hint: context.l10n.identifierHint,
                        icon: AppIcons.badge,
                        onChanged: controller.setIdentifier,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.email,
                        ],
                      ),
                      const SizedBox(height: 20),
                      VoteChainPasswordField(
                        label: context.l10n.passwordLabel,
                        hint: '••••••••',
                        onChanged: controller.setPassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Flexible so a longer language or a larger text size
                          // wraps instead of overflowing the screen.
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: AppSpacing.touchTargetMin,
                                  child: Checkbox(
                                    value: state.rememberMe,
                                    onChanged: (v) =>
                                        controller.setRememberMe(v ?? false),
                                    activeColor: AppColors.primaryDisplay,
                                    side: const BorderSide(
                                      color: AppColors.outlineVariant,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    context.l10n.rememberMe,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Flexible(
                            child: TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                              ),
                              onPressed: () =>
                                  context.push(AuthRoutes.forgotPassword),
                              child: Text(
                                context.l10n.forgotPasswordLink,
                                textAlign: TextAlign.end,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.primaryDisplay,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      VoteChainPrimaryButton(
                        label: context.l10n.loginButton,
                        icon: AppIcons.arrowForward,
                        isLoading: state.isSubmitting,
                        loadingLabel: context.l10n.loginLoading,
                        onPressed: () async {
                          final ok = await controller.submit();
                          if (ok && context.mounted) {
                            final user = ref.read(loginControllerProvider).user;
                            if (user != null) {
                              await navigateWithVerificationRestore(
                                ref,
                                GoRouter.of(context),
                                user,
                              );
                            }
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      VoteChainInlineLink(
                        prefix: context.l10n.noAccountPrefix,
                        linkText: context.l10n.registerLink,
                        alignLinkToBaseline: true,
                        onTap: () => context.push(AuthRoutes.register),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
