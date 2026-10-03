// Stitch: AI Face Registration - Processing (021b4471)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../verification/presentation/providers/verification_providers.dart';
import '../../../verification/presentation/verification_routes.dart';
import '../../domain/entities/face_processing_step.dart';
import '../face_registration_routes.dart';
import '../providers/face_registration_providers.dart';
import '../widgets/face_processing_widgets.dart';
import '../../../../l10n/l10n.dart';

/// Validates the liveness selfie, then compresses and uploads the CNIC photos
/// and selfie. Advances to the completion screen only when all succeed.
class AiFaceProcessingPage extends ConsumerStatefulWidget {
  const AiFaceProcessingPage({super.key});

  @override
  ConsumerState<AiFaceProcessingPage> createState() =>
      _AiFaceProcessingPageState();
}

class _AiFaceProcessingPageState extends ConsumerState<AiFaceProcessingPage> {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runPipeline());
  }

  Future<void> _runPipeline() async {
    if (_running || !mounted) return;
    final faceState = ref.read(faceRegistrationFlowControllerProvider);
    final selfiePath = faceState.selfiePath;
    if (selfiePath == null) {
      context.go(FaceRegistrationRoutes.register);
      return;
    }

    _running = true;
    try {
      final verification = ref.read(verificationFlowControllerProvider.notifier)
        ..resetDocumentUpload();

      final faceOk = await ref
          .read(faceRegistrationFlowControllerProvider.notifier)
          .validateSelfie();
      if (!mounted || !faceOk) return;

      final uploaded = await verification.uploadDocuments(
        selfiePath: selfiePath,
      );
      if (!mounted || !uploaded) return;

      context.go(FaceRegistrationRoutes.complete);
    } finally {
      _running = false;
    }
  }

  void _restartFaceCheck() {
    ref.read(faceRegistrationFlowControllerProvider.notifier).reset();
    context.go(FaceRegistrationRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(faceProcessingViewProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBack: true,
        onBack: _restartFaceCheck,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    context.l10n.faceProcTitle,
                    textAlign: TextAlign.center,
                    style: textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    context.l10n.faceProcBody,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FaceProcessingRing(progress: view.progress),
                  const SizedBox(height: AppSpacing.xxl),
                  FaceProcessingStepTile(
                    step: FaceProcessingStep.faceDetected,
                    activeStep: view.activeStep,
                    failedStep: view.failedStep,
                    title: context.l10n.faceProcDetected,
                  ),
                  FaceProcessingStepTile(
                    step: FaceProcessingStep.optimizingImages,
                    activeStep: view.activeStep,
                    failedStep: view.failedStep,
                    title: context.l10n.faceProcOptimize,
                  ),
                  FaceProcessingStepTile(
                    step: FaceProcessingStep.uploadingDocuments,
                    activeStep: view.activeStep,
                    failedStep: view.failedStep,
                    title: context.l10n.faceProcUpload,
                  ),
                  FaceProcessingStepTile(
                    step: FaceProcessingStep.complete,
                    activeStep: view.activeStep,
                    failedStep: view.failedStep,
                    title: context.l10n.faceProcReady,
                  ),
                  if (view.isFailed) ...[
                    const SizedBox(height: AppSpacing.lg),
                    if (view.errorMessage != null)
                      VoteChainFormError(message: view.errorMessage!),
                    const SizedBox(height: AppSpacing.md),
                    if (view.needsCnicRecapture)
                      VoteChainPrimaryButton(
                        label: context.l10n.faceRecaptureCnic,
                        onPressed: () =>
                            context.go(VerificationRoutes.uploadCnic),
                      )
                    else if (view.failedStep == FaceProcessingStep.faceDetected)
                      VoteChainPrimaryButton(
                        label: context.l10n.faceRepeatLiveness,
                        onPressed: _restartFaceCheck,
                      )
                    else ...[
                      VoteChainPrimaryButton(
                        label: context.l10n.faceRetryUpload,
                        onPressed: _runPipeline,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      VoteChainSecondaryButton(
                        label: context.l10n.faceBackToCapture,
                        onPressed: _restartFaceCheck,
                      ),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  const FacePrivacyNote(),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
