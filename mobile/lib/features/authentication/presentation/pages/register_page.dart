// Stitch: VoteChain Registration - Step 1 (04ad90aa)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/verification_restore_navigation.dart';
import '../../domain/email_address.dart';
import '../auth_routes.dart';
import '../providers/auth_controllers.dart';
import '../providers/auth_providers.dart';
import '../widgets/phone_field.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/error_messages.dart';

enum _RegisterField { name, cnic, email, phone, password, confirm }

/// Works out which field a validation or server message is about, so the
/// message can be shown right under that field.
_RegisterField? _fieldFor(String? message) {
  if (message == null) return null;
  final text = message.toLowerCase();
  if (text.contains('full name') || text.contains('name does not match')) {
    return _RegisterField.name;
  }
  if (text.contains('cnic') || text.contains('voter list')) {
    return _RegisterField.cnic;
  }
  if (text.contains('already registered with another account')) {
    return _RegisterField.cnic;
  }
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

  // Start from what was typed before, so Back from the CNIC step (or leaving
  // and returning) does not empty the form.
  late final _name = TextEditingController(
    text: ref.read(registerControllerProvider).fullName,
  );
  late final _cnic = TextEditingController(
    text: ref.read(registerControllerProvider).cnic,
  );
  late final _email = TextEditingController(
    text: ref.read(registerControllerProvider).email,
  );
  late final _password = TextEditingController(
    text: ref.read(registerControllerProvider).password,
  );
  late final _confirm = TextEditingController(
    text: ref.read(registerControllerProvider).confirmPassword,
  );

  /// True once the email field was edited, so an untouched form shows no error.
  bool _emailEdited = false;

  /// What is wrong with the email typed so far, shown while typing.
  String? _emailError(String email) {
    if (!_emailEdited && email.isEmpty) return null;
    final issue = EmailAddresses.check(email);
    return issue == null
        ? null
        : context.localize(EmailAddresses.message(issue));
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _name.dispose();
    _cnic.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Going to the login screen ends a half-finished registration: the account
  /// exists already, so the voter signs in again later instead of being sent
  /// back to the CNIC step when the app is reopened.
  Future<void> _leaveToLogin() async {
    final registered = ref.read(registerControllerProvider).user != null;
    if (registered) {
      await ref.read(authSessionProvider.notifier).clear();
      ref.read(registerControllerProvider.notifier).reset();
    }
    if (mounted) context.go(AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final errorField = _fieldFor(state.errorMessage);
    String? errorFor(_RegisterField field) =>
        errorField == field ? context.localize(state.errorMessage!) : null;

    return PopScope(
      // Android's Back button does the same as the one in the bar.
      canPop: state.user == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveToLogin();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceContainerLowest,
        appBar: VoteChainAppBar(
          showBrand: true,
          showBack: true,
          // Back to the login screen it was opened from.
          onBack: () => state.user != null
              ? _leaveToLogin()
              : context.canPop()
                  ? context.pop()
                  : context.go(AuthRoutes.login),
        ),
        body: VoteChainScrollForm(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VoteChainStepIndicator(
                currentStep: 1,
                totalSteps: 4,
                stepLabel: context.l10n.registerStep,
              ),
              const SizedBox(height: AppSpacing.xl),
              VoteChainPageHeader(
                title: context.l10n.registerTitle,
                subtitle: context.l10n.registerSubtitle,
                maxSubtitleWidth: double.infinity,
              ),
              const SizedBox(height: AppSpacing.lg),
              Column(
                children: [
                  VoteChainTextField(
                    label: context.l10n.fullNameLabel,
                    hint: context.l10n.fullNameHint,
                    icon: AppIcons.person,
                    controller: _name,
                    focusNode: _nodes[_RegisterField.name],
                    errorText: errorFor(_RegisterField.name),
                    onChanged: controller.setFullName,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainTextField(
                    label: context.l10n.fieldCnic,
                    hint: '35202-1234567-1',
                    icon: AppIcons.badge,
                    controller: _cnic,
                    focusNode: _nodes[_RegisterField.cnic],
                    errorText: errorFor(_RegisterField.cnic),
                    keyboardType: TextInputType.number,
                    latinInput: true,
                    inputFormatters: [_CnicFormatter()],
                    onChanged: controller.setCnic,
                    textInputAction: TextInputAction.next,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs + 2),
                    child: Text(
                      context.l10n.registerCnicHelp,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainTextField(
                    label: context.l10n.emailLabel,
                    hint: 'example@email.com',
                    icon: AppIcons.mail,
                    controller: _email,
                    focusNode: _nodes[_RegisterField.email],
                    errorText: errorFor(_RegisterField.email) ??
                        _emailError(state.email),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      _emailEdited = true;
                      controller.setEmail(value);
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PhoneField(
                    label: context.l10n.phoneLabel,
                    initialNumber: state.phone,
                    focusNode: _nodes[_RegisterField.phone],
                    errorText: errorFor(_RegisterField.phone),
                    onChanged: controller.setPhone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPasswordField(
                    label: context.l10n.passwordLabel,
                    hint: context.l10n.passwordHint,
                    controller: _password,
                    focusNode: _nodes[_RegisterField.password],
                    errorText: errorFor(_RegisterField.password),
                    onChanged: controller.setPassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPasswordField(
                    label: context.l10n.confirmPasswordLabel,
                    hint: context.l10n.confirmPasswordHint,
                    controller: _confirm,
                    focusNode: _nodes[_RegisterField.confirm],
                    errorText: errorFor(_RegisterField.confirm),
                    onChanged: controller.setConfirmPassword,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
              if (state.errorMessage != null && errorField == null) ...[
                const SizedBox(height: AppSpacing.md),
                VoteChainFormError(message: state.errorMessage!),
              ],
              const SizedBox(height: AppSpacing.lg),
              VoteChainPrimaryButton(
                label: context.l10n.commonContinue,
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
              VoteChainInfoBanner(message: context.l10n.registerInfo),
              const SizedBox(height: AppSpacing.xl),
              VoteChainInlineLink(
                prefix: context.l10n.haveAccountPrefix,
                linkText: context.l10n.loginLink,
                onTap: _leaveToLogin,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Types the CNIC as 35202-1234567-1: digits only, dashes added as you type.
class _CnicFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.length > 13 ? digits.substring(0, 13) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < capped.length; i++) {
      if (i == 5 || i == 12) buffer.write('-');
      buffer.write(capped[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
