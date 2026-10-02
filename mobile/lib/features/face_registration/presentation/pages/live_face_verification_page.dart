// Stitch: Live Face Verification (64067588)

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/votechain_form_error.dart';
import '../../../../shared/widgets/votechain_page_header.dart';
import '../../../../shared/widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_secondary_button.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../data/face_registration_assets.dart';
import '../../domain/liveness/liveness_challenge.dart';
import '../face_registration_routes.dart';
import '../liveness_messages.dart';
import '../providers/face_registration_providers.dart';
import '../providers/live_face_verification_controller.dart';
import '../widgets/face_scan_frame.dart';
import '../widgets/live_verification_widgets.dart';

/// On-device liveness check: centre → blink → turn left/right → centre,
/// then a still selfie is captured for administrator review.
class LiveFaceVerificationPage extends ConsumerStatefulWidget {
  const LiveFaceVerificationPage({super.key});

  @override
  ConsumerState<LiveFaceVerificationPage> createState() =>
      _LiveFaceVerificationPageState();
}

class _LiveFaceVerificationPageState
    extends ConsumerState<LiveFaceVerificationPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(liveFaceVerificationControllerProvider.notifier).start();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final controller =
        ref.read(liveFaceVerificationControllerProvider.notifier);
    if (lifecycle == AppLifecycleState.inactive ||
        lifecycle == AppLifecycleState.paused) {
      controller.pause();
    } else if (lifecycle == AppLifecycleState.resumed) {
      controller.resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LiveFaceVerificationState>(
      liveFaceVerificationControllerProvider,
      (previous, next) {
        final path = next.capturedSelfiePath;
        if (path != null && previous?.capturedSelfiePath != path) {
          ref
              .read(faceRegistrationFlowControllerProvider.notifier)
              .setCapturedSelfie(path);
          context.go(FaceRegistrationRoutes.processing);
        }
      },
    );

    final state = ref.watch(liveFaceVerificationControllerProvider);
    final controller =
        ref.read(liveFaceVerificationControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final snapshot = state.snapshot;
    final errorMessage = livenessErrorMessage(state);
    final camera = state.cameraController;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBack: true,
        onBack: () => context.go(FaceRegistrationRoutes.register),
        centerTitle: 'VoteChain | Identity Verification',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Liveness Check',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Follow the prompts so we can confirm a real person is '
                    'in front of the camera.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: FaceScanFrame(
                      imageUrl:
                          FaceRegistrationAssets.liveVerificationPlaceholder,
                      isAligned:
                          snapshot.isFacePositioned && !snapshot.isFailed,
                      showLiveBadge: state.isRunning,
                      label: livenessInstruction(state),
                      preview: camera != null && camera.value.isInitialized
                          ? _CameraOvalPreview(controller: camera)
                          : const _CameraPlaceholder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: snapshot.progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    backgroundColor: AppColors.surfaceVariant,
                    color: AppColors.primaryDisplay,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LiveVerificationCheckTile(
                    icon: Icons.center_focus_strong_outlined,
                    label: 'Face centered',
                    isMet: snapshot.isStepDone(LivenessStep.positionFace),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LiveVerificationCheckTile(
                    icon: Icons.remove_red_eye_outlined,
                    label: 'Blink your eyes',
                    isMet: snapshot.isStepDone(LivenessStep.blink),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LiveVerificationCheckTile(
                    icon: Icons.swap_horiz,
                    label: 'Turn head left and right',
                    isMet: snapshot.isStepDone(LivenessStep.turnHead),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LiveVerificationCheckTile(
                    icon: Icons.straighten,
                    label: 'Look straight',
                    isMet: snapshot.isStepDone(LivenessStep.returnToCenter),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: const [
                      LiveVerificationTrustChip(
                        icon: Icons.phone_android_outlined,
                        label: 'On-Device',
                      ),
                      SizedBox(width: AppSpacing.sm),
                      LiveVerificationTrustChip(
                        icon: Icons.sensors,
                        label: 'Liveness Detection',
                      ),
                      SizedBox(width: AppSpacing.sm),
                      LiveVerificationTrustChip(
                        icon: Icons.shield_outlined,
                        label: 'Admin Review',
                      ),
                    ],
                  ),
                  if (errorMessage != null &&
                      (snapshot.isFailed || state.canRetry)) ...[
                    const SizedBox(height: AppSpacing.lg),
                    VoteChainFormError(message: errorMessage),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  VoteChainPrimaryButton(
                    label:
                        state.cameraStatus == FaceCameraStatus.permissionDenied
                            ? 'Allow Camera Access'
                            : 'Try Again',
                    icon: AppIcons.faceRetouching,
                    isLoading: !state.canRetry,
                    loadingLabel: state.isCapturing
                        ? 'Capturing...'
                        : 'Liveness check in progress...',
                    onPressed: state.canRetry ? controller.retry : null,
                  ),
                  if (state.canRetry) ...[
                    const SizedBox(height: AppSpacing.md),
                    VoteChainSecondaryButton(
                      label: 'Back',
                      onPressed: () =>
                          context.go(FaceRegistrationRoutes.register),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your selfie is sent securely for administrator review '
                    'and is never stored on-chain.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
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

/// Camera preview cropped to fill the oval scan frame.
class _CameraOvalPreview extends StatelessWidget {
  const _CameraOvalPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) return CameraPreview(controller);

    // previewSize is reported in landscape; swap for the portrait oval.
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(controller),
      ),
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceContainerHigh,
      child: Icon(
        Icons.videocam_outlined,
        size: 56,
        color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
      ),
    );
  }
}
