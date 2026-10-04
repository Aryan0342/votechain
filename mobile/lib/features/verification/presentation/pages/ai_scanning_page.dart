// Stitch: AI Identity Verification - Scanning (b03026d5)

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../theme/app_colors.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/entities/verification_phase.dart';
import '../providers/verification_providers.dart';
import '../verification_routes.dart';
import '../widgets/cnic_scan_visual.dart';
import '../../../../l10n/l10n.dart';

/// AI scanning animation — auto-advances to review when OCR completes.
class AiScanningPage extends ConsumerStatefulWidget {
  const AiScanningPage({super.key});

  @override
  ConsumerState<AiScanningPage> createState() => _AiScanningPageState();
}

class _AiScanningPageState extends ConsumerState<AiScanningPage> {
  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScan());
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  Future<void> _startScan() async {
    final controller = ref.read(verificationFlowControllerProvider.notifier);
    setState(() => _slow = false);
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _slow = true);
    });

    await controller.runScanPipeline();
    _slowTimer?.cancel();
    if (!mounted) return;
    final flowState = ref.read(verificationFlowControllerProvider);
    if (flowState.extraction != null && !flowState.scanFailed) {
      context.go(VerificationRoutes.review);
    }
    // A failed scan stays here and explains what to do (see build).
  }

  Future<void> _retakeFront() async {
    ref.read(verificationFlowControllerProvider.notifier).discardFrontPhoto();
    if (mounted) context.go(VerificationRoutes.uploadCnic);
  }

  bool _stepComplete(ScanPipelineStep step, ScanPipelineStep active) =>
      step.index < active.index;

  bool _stepActive(ScanPipelineStep step, ScanPipelineStep active) =>
      step == active;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verificationFlowControllerProvider);
    final activeStep = state.activeScanStep;
    final textTheme = Theme.of(context).textTheme;
    final progress = scanProgressForStep(activeStep);
    final failed = state.scanFailed && !state.isScanning;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBack: true,
        onBack: () => context.go(VerificationRoutes.uploadCnic),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: failed
                  ? _ScanFailure(
                      imagePath: state.cnicFrontImagePath,
                      onRetake: _retakeFront,
                      onTryAgain: _startScan,
                    )
                  : Column(
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          context.l10n.scanTitle,
                          textAlign: TextAlign.center,
                          style: textTheme.displayMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          context.l10n.scanBody,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        CnicScanVisual(
                          progress: progress,
                          imagePath: state.cnicFrontImagePath,
                        ),
                        if (_slow) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            context.l10n.scanLongWait,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxl),
                        ScanStepCard(
                          title: context.l10n.scanUploadTitle,
                          subtitle: context.l10n.scanUploadSub,
                          isComplete: _stepComplete(
                            ScanPipelineStep.uploadComplete,
                            activeStep,
                          ),
                          isActive: _stepActive(
                            ScanPipelineStep.uploadComplete,
                            activeStep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ScanStepCard(
                          title: context.l10n.scanDetectTitle,
                          subtitle: context.l10n.scanDetectSub,
                          isComplete: _stepComplete(
                            ScanPipelineStep.detectingDocument,
                            activeStep,
                          ),
                          isActive: _stepActive(
                            ScanPipelineStep.detectingDocument,
                            activeStep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ScanStepCard(
                          title: context.l10n.scanExtractTitle,
                          subtitle: context.l10n.scanExtractSub,
                          isComplete: _stepComplete(
                            ScanPipelineStep.extractingInformation,
                            activeStep,
                          ),
                          isActive: _stepActive(
                            ScanPipelineStep.extractingInformation,
                            activeStep,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ScanStepCard(
                          title: context.l10n.scanFaceTitle,
                          subtitle: context.l10n.scanFaceSub,
                          isComplete: _stepComplete(
                            ScanPipelineStep.faceVerification,
                            activeStep,
                          ),
                          isActive: _stepActive(
                            ScanPipelineStep.faceVerification,
                            activeStep,
                          ),
                          isPending: activeStep.index <
                              ScanPipelineStep.faceVerification.index,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the CNIC could not be read: what happened and what to do.
class _ScanFailure extends StatelessWidget {
  const _ScanFailure({
    required this.imagePath,
    required this.onRetake,
    required this.onTryAgain,
  });

  final String? imagePath;
  final VoidCallback onRetake;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    Widget tip(String text) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 20,
                color: AppColors.primaryDisplay,
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(child: Text(text, style: textTheme.bodyMedium)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.document_scanner_outlined,
              size: 34,
              color: AppColors.warning,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.scanFailedTitle,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.scanFailedBody,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (imagePath != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 1.586,
              child: ColoredBox(
                color: Colors.black,
                child: Image.file(
                  File(imagePath!),
                  fit: BoxFit.contain,
                  cacheWidth: 900,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        tip(l10n.scanTipLight),
        tip(l10n.scanTipFlat),
        tip(l10n.scanTipFrame),
        const SizedBox(height: AppSpacing.lg),
        VoteChainPrimaryButton(
          label: l10n.scanRetakeFront,
          icon: Icons.photo_camera_outlined,
          onPressed: onRetake,
        ),
        const SizedBox(height: AppSpacing.md),
        VoteChainSecondaryButton(
          label: l10n.scanTryAgain,
          onPressed: onTryAgain,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
