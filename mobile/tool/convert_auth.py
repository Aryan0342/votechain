# -*- coding: utf-8 -*-
"""Migrates the auth pages and the shared message widgets to localized text."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from convlib import ERRORS, L10N, ensure_import, read, sub, write  # noqa: E402

# ---------------------------------------------------------------- login
p = 'features/authentication/presentation/pages/login_page.dart'
s = read(p)
s = sub(s, """                      const VoteChainPageHeader(
                        title: 'Welcome Back',
                        subtitle:
                            'Login to continue your secure voting journey.',
                        maxSubtitleWidth: double.infinity,
                      ),""", """                      VoteChainPageHeader(
                        title: context.l10n.loginTitle,
                        subtitle: context.l10n.loginSubtitle,
                        maxSubtitleWidth: double.infinity,
                      ),""")
s = sub(s, "label: 'Email or CNIC',\n                        hint: 'Enter your credentials',",
        "label: context.l10n.identifierLabel,\n                        hint: context.l10n.identifierHint,")
s = sub(s, "label: 'Password',\n                        hint: '••••••••',",
        "label: context.l10n.passwordLabel,\n                        hint: '••••••••',")
s = sub(s, "'Remember Me',", "context.l10n.rememberMe,")
s = sub(s, "'Forgot Password?',", "context.l10n.forgotPasswordLink,")
s = sub(s, "label: 'Login',", "label: context.l10n.loginButton,")
s = sub(s, "loadingLabel: 'Securing Connection...',", "loadingLabel: context.l10n.loginLoading,")
s = sub(s, "prefix: \"Don't have an account? \",\n                        linkText: 'Register',",
        "prefix: context.l10n.noAccountPrefix,\n                        linkText: context.l10n.registerLink,")
s = ensure_import(s, p, L10N)
write(p, s)

# ---------------------------------------------------------------- register
p = 'features/authentication/presentation/pages/register_page.dart'
s = read(p)
s = sub(s, """            const VoteChainStepIndicator(
              currentStep: 1,
              totalSteps: 4,
              stepLabel: 'Personal Information',
            ),""", """            VoteChainStepIndicator(
              currentStep: 1,
              totalSteps: 4,
              stepLabel: context.l10n.registerStep,
            ),""")
s = sub(s, """            const VoteChainPageHeader(
              title: 'Create Your Account',
              subtitle:
                  'Register to participate in secure blockchain-based elections.',
              maxSubtitleWidth: double.infinity,
            ),""", """            VoteChainPageHeader(
              title: context.l10n.registerTitle,
              subtitle: context.l10n.registerSubtitle,
              maxSubtitleWidth: double.infinity,
            ),""")
s = sub(s, "label: 'Full Name',\n                    hint: 'Enter your full name',",
        "label: context.l10n.fullNameLabel,\n                    hint: context.l10n.fullNameHint,")
s = sub(s, "label: 'Email Address',", "label: context.l10n.emailLabel,")
s = sub(s, "label: 'Phone Number',", "label: context.l10n.phoneLabel,")
s = sub(s, "label: 'Password',\n                    hint: 'Min. 8 characters',",
        "label: context.l10n.passwordLabel,\n                    hint: context.l10n.passwordHint,")
s = sub(s, "label: 'Confirm Password',\n                    hint: 'Repeat your password',",
        "label: context.l10n.confirmPasswordLabel,\n                    hint: context.l10n.confirmPasswordHint,")
s = sub(s, "label: 'Continue',", "label: context.l10n.commonContinue,")
s = sub(s, """            const VoteChainInfoBanner(
              message:
                  'The next step will verify your identity using your CNIC and facial recognition to ensure a secure voting environment.',
            ),""", """            VoteChainInfoBanner(message: context.l10n.registerInfo),""")
s = sub(s, "prefix: 'Already have an account? ',\n              linkText: 'Login',",
        "prefix: context.l10n.haveAccountPrefix,\n              linkText: context.l10n.loginLink,")
# server / validation messages shown under a field are translated too
s = sub(s, "errorField == field ? state.errorMessage : null;",
        "errorField == field ? context.localize(state.errorMessage!) : null;")
s = ensure_import(s, p, L10N)
s = ensure_import(s, p, ERRORS)
write(p, s)

# ---------------------------------------------------------------- forgot
p = 'features/authentication/presentation/pages/forgot_password_page.dart'
s = read(p)
s = sub(s, """                  const VoteChainPageHeader(
                    title: 'Forgot Password?',
                    subtitle:
                        "Enter your registered email address or CNIC. We'll send you a secure password reset link.",
                    maxSubtitleWidth: 360,
                  ),""", """                  VoteChainPageHeader(
                    title: context.l10n.forgotTitle,
                    subtitle: context.l10n.forgotSubtitle,
                    maxSubtitleWidth: 360,
                  ),""")
s = sub(s, "label: 'Email or CNIC',\n                    hint: 'e.g. john@example.com',",
        "label: context.l10n.identifierLabel,\n                    hint: context.l10n.forgotHint,")
s = sub(s, "label: 'Send Reset Link',", "label: context.l10n.sendResetLink,")
s = sub(s, "loadingLabel: 'Sending...',", "loadingLabel: context.l10n.sendingLabel,")
s = sub(s, "label: 'Back to Login',", "label: context.l10n.backToLogin,")
s = sub(s, """                child: const VoteChainSuccessBanner(
                  message: 'Password reset link sent successfully.',
                ),""", """                child: VoteChainSuccessBanner(
                  message: context.l10n.resetLinkSent,
                ),""")
s = ensure_import(s, p, L10N)
write(p, s)

# ---------------------------------------------------------------- shared
p = 'shared/widgets/votechain_form_error.dart'
s = read(p)
s = sub(s, "    return Text(\n      message,", "    return Text(\n      context.localize(message),")
s = ensure_import(s, p, ERRORS)
write(p, s)

p = 'shared/widgets/votechain_state_views.dart'
s = read(p)
s = sub(s, """  const VoteChainMessageView.error({
    super.key,
    required this.message,
    this.onAction,
  })  : title = 'Something went wrong',
        icon = AppIcons.error,
        iconColor = AppColors.errorText,
        actionLabel = 'Try again';""", """  const VoteChainMessageView.error({
    super.key,
    required this.message,
    this.onAction,
  })  : title = null,
        icon = AppIcons.error,
        iconColor = AppColors.errorText,
        actionLabel = null,
        isError = true;""")
s = sub(s, """    this.actionLabel,
    this.onAction,
  });
""", """    this.actionLabel,
    this.onAction,
  }) : isError = false;
""")
s = sub(s, "  final VoidCallback? onAction;\n", "  final VoidCallback? onAction;\n\n  /// The error variant fills in its (translated) title and \"Try again\".\n  final bool isError;\n")
open('/tmp/_unused', 'w').close() if False else None
write(p, s)
print('auth + shared (part 1) done')
