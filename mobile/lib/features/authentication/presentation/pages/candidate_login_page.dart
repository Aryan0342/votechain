import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_logo.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_password_field.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../candidate/presentation/candidate_routes.dart';
import '../../domain/failures/auth_failure.dart';
import '../providers/auth_providers.dart';

/// Login for candidates. Candidates cannot vote, so they get their own door and
/// land in their own portal; a voter account entered here is turned away.
class CandidateLoginPage extends ConsumerStatefulWidget {
  const CandidateLoginPage({super.key});

  @override
  ConsumerState<CandidateLoginPage> createState() => _CandidateLoginPageState();
}

class _CandidateLoginPageState extends ConsumerState<CandidateLoginPage> {
  String _email = '';
  String _password = '';
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    final notCandidate = context.l10n.candLoginNotCandidate;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref
          .read(loginUseCaseProvider)(identifier: _email, password: _password);
      if (!user.isCandidate) {
        await ref.read(authSessionProvider.notifier).clear();
        if (mounted) setState(() => _error = notCandidate);
        return;
      }
      ref.read(authSessionProvider.notifier).setUser(user);
      if (mounted) context.go(CandidateRoutes.home);
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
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
                  const VoteChainLogo(size: 80),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPageHeader(
                    title: l10n.candLoginTitle,
                    subtitle: l10n.candLoginSubtitle,
                    maxSubtitleWidth: double.infinity,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  VoteChainFormErrorBlock(message: _error),
                  VoteChainTextField(
                    label: l10n.identifierLabel,
                    hint: l10n.identifierHint,
                    icon: AppIcons.badge,
                    onChanged: (v) => setState(() {
                      _email = v;
                      _error = null;
                    }),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                  ),
                  const SizedBox(height: 20),
                  VoteChainPasswordField(
                    label: l10n.passwordLabel,
                    hint: '••••••••',
                    onChanged: (v) => setState(() {
                      _password = v;
                      _error = null;
                    }),
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VoteChainPrimaryButton(
                    label: l10n.loginButton,
                    icon: AppIcons.arrowForward,
                    isLoading: _busy,
                    loadingLabel: l10n.loginLoading,
                    onPressed: _busy || _email.trim().isEmpty || _password.isEmpty
                        ? null
                        : _submit,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.candLoginBack),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
