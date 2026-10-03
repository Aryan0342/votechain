# -*- coding: utf-8 -*-
"""Shared widgets: message view, step headers, stepper, letter spacing."""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from convlib import ERRORS, L10N, ensure_import, read, sub, write  # noqa: E402

# ---- message view uses translated title / action for the error variant ----
p = 'shared/widgets/votechain_state_views.dart'
s = read(p)
s = sub(s, """    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSpacing.xxl, color: iconColor),
            const SizedBox(height: AppSpacing.md),
            if (title != null) ...[
              Text(
                title!,""", """    final textTheme = Theme.of(context).textTheme;
    final title = isError ? context.l10n.commonSomethingWrong : this.title;
    final actionLabel = isError ? context.l10n.commonTryAgain : this.actionLabel;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSpacing.xxl, color: iconColor),
            const SizedBox(height: AppSpacing.md),
            if (title != null) ...[
              Text(
                title,""")
s = sub(s, "            Text(\n              message,\n              textAlign: TextAlign.center,",
        "            Text(\n              context.localize(message),\n              textAlign: TextAlign.center,")
s = sub(s, "label: actionLabel!,", "label: actionLabel,")
s = ensure_import(s, p, L10N)
s = ensure_import(s, p, ERRORS)
write(p, s)

# ---- step indicators ------------------------------------------------------
p = 'shared/widgets/votechain_step_indicator.dart'
s = read(p)
s = sub(s, "'STEP $currentStep OF $totalSteps'.toUpperCase(),",
        "context.l10n.stepOf(currentStep, totalSteps),")
s = sub(s, "letterSpacing: 1.2,", "letterSpacing: context.tracking(1.2),")
s = ensure_import(s, p, L10N)
s = ensure_import(s, p, 'theme/app_typography.dart')
write(p, s)

p = 'features/verification/presentation/widgets/verification_step_header.dart'
s = read(p)
s = sub(s, "    this.stepLabel = 'Identity Verification',\n  });", "    this.stepLabel,\n  });")
s = sub(s, "  final String stepLabel;", "  /// Defaults to the translated \"Identity Verification\".\n  final String? stepLabel;")
s = sub(s, "'STEP $currentStep OF $totalSteps'.toUpperCase(),",
        "context.l10n.stepOf(currentStep, totalSteps),")
s = sub(s, "letterSpacing: 1,", "letterSpacing: context.tracking(1),")
s = sub(s, "            Text(\n              stepLabel,", "            Text(\n              stepLabel ?? context.l10n.verifyStepLabel,")
s = ensure_import(s, p, L10N)
s = ensure_import(s, p, 'theme/app_typography.dart')
write(p, s)

p = 'shared/widgets/votechain_progress_stepper.dart'
s = read(p)
s = sub(s, """      label: 'Step ${currentIndex + 1} of ${steps.length}: '
          '${steps[currentIndex]}',""", """      label: context.l10n.stepSemantics(
        currentIndex + 1,
        steps.length,
        steps[currentIndex],
      ),""")
s = ensure_import(s, p, L10N)
write(p, s)

# ---- letter-spacing helper: Urdu letters join, so they must not be spaced ----
p = 'theme/app_typography.dart'
s = read(p)
s = sub(s, "abstract final class AppTypography {", """/// `context.tracking(1.2)`: letter spacing that is dropped for Urdu, whose
/// letters join into each other and break apart when spaced.
extension AppTypographyContext on BuildContext {
  double tracking(double value) =>
      AppTypography.isUrdu(Localizations.localeOf(this)) ? 0 : value;
}

abstract final class AppTypography {""")
write(p, s)
print('shared done')
