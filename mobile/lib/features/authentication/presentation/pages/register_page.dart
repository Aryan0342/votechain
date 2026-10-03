// Stitch: VoteChain Registration - Step 1 (04ad90aa)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_info_banner.dart';
import '../../../../shared/widgets/votechain_inline_link.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_password_field.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_scroll_form.dart';
import '../../../../shared/widgets/votechain_step_indicator.dart';
import '../../../../shared/widgets/votechain_surface_card.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/verification_restore_navigation.dart';
import '../auth_routes.dart';
import '../providers/auth_controllers.dart';

enum _RegisterField { name, email, phone, password, confirm }

/// Works out which field a validation or server message is about, so the
/// message can be shown right under that field.
_RegisterField? _fieldFor(String? message) {
  if (message == null) return null;
  final text = message.toLowerCase();
  if (text.contains('full name')) return _RegisterField.name;
  if (text.contains('email')) return _RegisterField.email;
  if (text.contains('phone')) return _RegisterField.phone;
  if (text.contains('do not match')) return _RegisterField.confirm;
  if (text.contains('password')) return _RegisterField.password;
  return null;
}

/// Registration step 1 — personal information.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final Map<_RegisterField, FocusNode> _nodes = {
    for (final field in _RegisterField.values) field: FocusNode(),
  };

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final errorField = _fieldFor(state.errorMessage);
    String? errorFor(_RegisterField field) =>
        errorField == field ? state.errorMessage : null;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBrand: true,
        showBack: true,
        // Back to the login screen it was opened from.
        onBack: () => context.canPop()
            ? context.pop()
            : context.go(AuthRoutes.login),
      ),
      body: VoteChainScrollForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VoteChainStepIndicator(
              currentStep: 1,
              totalSteps: 4,
              stepLabel: 'Personal Information',
            ),
            const SizedBox(height: AppSpacing.xl),
            const VoteChainPageHeader(
              title: 'Create Your Account',
              subtitle:
                  'Register to participate in secure blockchain-based elections.',
              maxSubtitleWidth: double.infinity,
            ),
            const SizedBox(height: AppSpacing.lg),
            VoteChainSurfaceCard(
              color: AppColors.surfaceContainer.withValues(alpha: 0.7),
              child: Column(
                children: [
                  VoteChainTextField(
                    label: 'Full Name',
                    hint: 'Enter your full name',
                    icon: AppIcons.person,
                    focusNode: _nodes[_RegisterField.name],
                    errorText: errorFor(_RegisterField.name),
                    onChanged: controller.setFullName,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainTextField(
                    label: 'Email Address',
                    hint: 'example@email.com',
                    icon: AppIcons.mail,
                    focusNode: _nodes[_RegisterField.email],
                    errorText: errorFor(_RegisterField.email),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: controller.setEmail,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainTextField(
                    label: 'Phone Number',
                    hint: '+92 300 0000000',
                    icon: AppIcons.call,
                    focusNode: _nodes[_RegisterField.phone],
                    errorText: errorFor(_RegisterField.phone),
                    keyboardType: TextInputType.phone,
                    onChanged: controller.setPhone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPasswordField(
                    label: 'Password',
                    hint: 'Min. 8 characters',
                    focusNode: _nodes[_RegisterField.password],
                    errorText: errorFor(_RegisterField.password),
                    onChanged: controller.setPassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPasswordField(
                    label: 'Confirm Password',
                    hint: 'Repeat your password',
                    focusNode: _nodes[_RegisterField.confirm],
                    errorText: errorFor(_RegisterField.confirm),
                    onChanged: controller.setConfirmPassword,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
            if (state.errorMessage != null && errorField == null) ...[
              const SizedBox(height: AppSpacing.md),
              VoteChainFormError(message: state.errorMessage!),
            ],
            const SizedBox(height: AppSpacing.lg),
            VoteChainPrimaryButton(
              label: 'Continue',
              icon: AppIcons.arrowForward,
              isLoading: state.isSubmitting,
              onPressed: () async {
                final ok = await controller.submit();
                if (!ok) {
                  // Jump to the field the error is about so it is in view.
                  final message =
                      ref.read(registerControllerProvider).errorMessage;
                  final field = _fieldFor(message);
                  if (field != null) _nodes[field]?.requestFocus();
                }
                if (ok && context.mounted) {
                  final user = ref.read(registerControllerProvider).user;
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
            const VoteChainInfoBanner(
              message:
                  'The next step will verify your identity using your CNIC and facial recognition to ensure a secure voting environment.',
            ),
            const SizedBox(height: AppSpacing.xl),
            VoteChainInlineLink(
              prefix: 'Already have an account? ',
              linkText: 'Login',
              onTap: () => context.go(AuthRoutes.login),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
