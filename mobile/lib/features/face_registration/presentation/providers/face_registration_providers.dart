import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../verification/domain/entities/verification_documents.dart';
import '../../../verification/presentation/providers/verification_providers.dart';
import '../../data/mlkit_face_registration_repository.dart';
import '../../domain/entities/face_processing_step.dart';
import '../../domain/entities/face_registration_result.dart';
import '../../domain/failures/face_registration_failure.dart';
import '../../domain/repositories/face_registration_repository.dart';

final faceRegistrationRepositoryProvider =
    Provider<FaceRegistrationRepository>((ref) {
  final repository = MlKitFaceRegistrationRepository();
  ref.onDispose(repository.close);
  return repository;
});

/// Shared face registration flow state (liveness selfie → validation).
class FaceRegistrationFlowState {
  const FaceRegistrationFlowState({
    this.selfiePath,
    this.result,
    this.isValidating = false,
    this.validationError,
  });

  /// Still selfie captured after the live liveness challenge passed.
  final String? selfiePath;

  /// Set once the still selfie was validated (exactly one face).
  final FaceRegistrationResult? result;
  final bool isValidating;
  final String? validationError;

  bool get hasSelfie => selfiePath != null;
}

class FaceRegistrationFlowController
    extends StateNotifier<FaceRegistrationFlowState> {
  FaceRegistrationFlowController(this._repository)
      : super(const FaceRegistrationFlowState());

  final FaceRegistrationRepository _repository;

  /// Stores the selfie captured after a passed liveness challenge.
  void setCapturedSelfie(String path) {
    state = FaceRegistrationFlowState(selfiePath: path);
  }

  /// Runs face detection on the captured still selfie.
  Future<bool> validateSelfie() async {
    final path = state.selfiePath;
    if (path == null) {
      state = const FaceRegistrationFlowState(
        validationError:
            'No selfie was captured. Please complete the liveness check.',
      );
      return false;
    }
    if (state.result?.selfiePath == path) return true;

    state = FaceRegistrationFlowState(selfiePath: path, isValidating: true);
    try {
      final result = await _repository.validateSelfie(path);
      if (!mounted) return false;
      state = FaceRegistrationFlowState(selfiePath: path, result: result);
      return true;
    } on FaceRegistrationFailure catch (error) {
      if (!mounted) return false;
      state = FaceRegistrationFlowState(
        selfiePath: path,
        validationError: error.message,
      );
      return false;
    } catch (_) {
      if (!mounted) return false;
      state = FaceRegistrationFlowState(
        selfiePath: path,
        validationError: 'Could not check your selfie. Please try again.',
      );
      return false;
    }
  }

  /// Discards the captured selfie so the liveness check runs again.
  void reset() {
    state = const FaceRegistrationFlowState();
  }
}

final faceRegistrationFlowControllerProvider = StateNotifierProvider<
    FaceRegistrationFlowController, FaceRegistrationFlowState>(
  (ref) => FaceRegistrationFlowController(
    ref.watch(faceRegistrationRepositoryProvider),
  ),
);

/// What the processing screen shows, derived from face + upload state.
class FaceProcessingView {
  const FaceProcessingView({
    required this.activeStep,
    required this.progress,
    this.failedStep,
    this.errorMessage,
    this.needsCnicRecapture = false,
  });

  final FaceProcessingStep activeStep;
  final double progress;
  final FaceProcessingStep? failedStep;
  final String? errorMessage;
  final bool needsCnicRecapture;

  bool get isFailed => failedStep != null;
  bool get isComplete => activeStep == FaceProcessingStep.complete;
}

final faceProcessingViewProvider = Provider<FaceProcessingView>((ref) {
  final face = ref.watch(faceRegistrationFlowControllerProvider);
  final upload = ref.watch(verificationFlowControllerProvider);

  if (face.validationError != null) {
    return FaceProcessingView(
      activeStep: FaceProcessingStep.faceDetected,
      progress: 0.1,
      failedStep: FaceProcessingStep.faceDetected,
      errorMessage: face.validationError,
    );
  }
  if (face.result == null) {
    return const FaceProcessingView(
      activeStep: FaceProcessingStep.faceDetected,
      progress: 0.1,
    );
  }

  switch (upload.uploadStage) {
    case VerificationUploadStage.idle:
    case VerificationUploadStage.preparing:
      return const FaceProcessingView(
        activeStep: FaceProcessingStep.optimizingImages,
        progress: 0.3,
      );
    case VerificationUploadStage.uploading:
      return FaceProcessingView(
        activeStep: FaceProcessingStep.uploadingDocuments,
        progress: 0.4 + upload.uploadProgress * 0.55,
      );
    case VerificationUploadStage.uploaded:
      return const FaceProcessingView(
        activeStep: FaceProcessingStep.complete,
        progress: 1,
      );
    case VerificationUploadStage.failed:
      return FaceProcessingView(
        activeStep: FaceProcessingStep.uploadingDocuments,
        progress: 0.4,
        failedStep: upload.needsCnicRecapture
            ? FaceProcessingStep.optimizingImages
            : FaceProcessingStep.uploadingDocuments,
        errorMessage: upload.errorMessage,
        needsCnicRecapture: upload.needsCnicRecapture,
      );
  }
});
