import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/error_messages.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_info_banner.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_scroll_form.dart';
import '../../../../shared/widgets/votechain_text_button.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/verification_restore_navigation.dart';
import '../../domain/email_address.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/failures/auth_failure.dart';
import '../auth_routes.dart';
import '../providers/auth_providers.dart';

/// Asks for the 6-digit code that was emailed to a new voter.
///
/// Opening the page sends the code, so it also works for a voter who closed the
/// app after registering and signs in again later.
class EmailVerificationPage extends ConsumerStatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  ConsumerState<EmailVerificationPage> createState() =>
      _EmailVerificationPageState();
}

class _EmailVerificationPageState extends ConsumerState<EmailVerificationPage> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  bool _sending = false;
  bool _verifying = false;

  /// True once a code is on its way, so the page never claims so before.
  bool _codeSent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _send());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    _secondsLeft = seconds;
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _send() async {
    if (!mounted || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final retryAfter = await ref.read(authRepositoryProvider).sendEmailCode();
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _startCountdown(retryAfter);
      });
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verify() async {
    if (_verifying) return;
    final code = _code.text;
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final user = await ref.read(authRepositoryProvider).verifyEmail(code);
      if (!mounted) return;
      ref.read(authSessionProvider.notifier).setUser(user);
      await navigateWithVerificationRestore(ref, GoRouter.of(context), user);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _changeEmail(String current) async {
    final user = await showDialog<AuthUser>(
      context: context,
      builder: (_) => _ChangeEmailDialog(current: current),
    );
    if (user == null || !mounted || user.email == current) return;
    ref.read(authSessionProvider.notifier).setUser(user);
    _timer?.cancel();
    _code.clear();
    setState(() {
      _codeSent = false;
      _secondsLeft = 0;
    });
    await _send();
  }

  /// The account exists already: signing in again comes back to this page.
  Future<void> _leave() async {
    await ref.read(authSessionProvider.notifier).clear();
    if (mounted) context.go(AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = ref.watch(authSessionProvider)?.email ?? '';
    // Keeps the address readable inside a right-to-left sentence.
    final shownEmail = '\u2066$email\u2069';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceContainerLowest,
        appBar: VoteChainAppBar(
          showBrand: true,
          showBack: true,
          onBack: _leave,
        ),
        body: VoteChainScrollForm(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              VoteChainPageHeader(
                title: l10n.verifyEmailTitle,
                subtitle: _codeSent
                    ? l10n.verifyEmailSent(shownEmail)
                    : l10n.verifyEmailFor(shownEmail),
                maxSubtitleWidth: double.infinity,
              ),
              const SizedBox(height: AppSpacing.xl),
              VoteChainTextField(
                label: l10n.verifyEmailCodeLabel,
                hint: '123456',
                icon: AppIcons.mail,
                controller: _code,
                errorText: _error == null ? null : context.localize(_error!),
                keyboardType: TextInputType.number,
                latinInput: true,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _verify(),
              ),
              const SizedBox(height: AppSpacing.lg),
              VoteChainPrimaryButton(
                label: l10n.verifyEmailButton,
                icon: AppIcons.arrowForward,
                isLoading: _verifying,
                onPressed: _verify,
              ),
              const SizedBox(height: AppSpacing.md),
              VoteChainTextButton(
                label: _secondsLeft > 0
                    ? l10n.verifyEmailResendIn(_secondsLeft)
                    : l10n.verifyEmailResend,
                expanded: true,
                onPressed: _sending || _secondsLeft > 0 ? null : _send,
              ),
              const SizedBox(height: AppSpacing.sm),
              VoteChainTextButton(
                label: l10n.verifyEmailChange,
                expanded: true,
                onPressed:
                    _sending || _verifying ? null : () => _changeEmail(email),
              ),
              const SizedBox(height: AppSpacing.lg),
              VoteChainInfoBanner(message: l10n.verifyEmailSpamHint),
            ],
          ),
        ),
      ),
    );
  }
}

/// Corrects a mistyped address. Closes with the updated user.
class _ChangeEmailDialog extends ConsumerStatefulWidget {
  const _ChangeEmailDialog({required this.current});

  final String current;

  @override
  ConsumerState<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<_ChangeEmailDialog> {
  late final _email = TextEditingController(text: widget.current);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _check(String value) {
    final issue = EmailAddresses.check(value);
    return issue == null ? null : EmailAddresses.message(issue);
  }

  Future<void> _save() async {
    if (_saving) return;
    final problem = _check(_email.text);
    setState(() {
      _error = problem;
      _saving = problem == null;
    });
    if (problem != null) return;
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .changeEmail(_email.text.trim());
      if (mounted) Navigator.of(context).pop(user);
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() {
          _error = failure.message;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.verifyEmailChange),
      content: SingleChildScrollView(
        child: VoteChainTextField(
          label: l10n.emailLabel,
          hint: 'example@email.com',
          icon: AppIcons.mail,
          controller: _email,
          errorText: _error == null ? null : context.localize(_error!),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onChanged: (value) => setState(() => _error = _check(value)),
          onSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
