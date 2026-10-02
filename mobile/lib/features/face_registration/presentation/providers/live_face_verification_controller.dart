import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/face_liveness_camera.dart';
import '../../domain/failures/face_registration_failure.dart';
import '../../domain/liveness/liveness_challenge.dart';

/// Front camera lifecycle on the live verification screen.
enum FaceCameraStatus {
  initializing,
  ready,
  paused,
  permissionDenied,
  unavailable,
  error,
}

class LiveFaceVerificationState {
  const LiveFaceVerificationState({
    this.cameraStatus = FaceCameraStatus.initializing,
    this.cameraController,
    this.snapshot = const LivenessSnapshot(),
    this.isCapturing = false,
    this.capturedSelfiePath,
    this.errorMessage,
  });

  final FaceCameraStatus cameraStatus;

  /// Open camera for the live preview (null while closed).
  final CameraController? cameraController;
  final LivenessSnapshot snapshot;
  final bool isCapturing;

  /// Set once the challenge passed and the still selfie was captured.
  final String? capturedSelfiePath;
  final String? errorMessage;

  bool get isRunning =>
      cameraStatus == FaceCameraStatus.ready &&
      !snapshot.isFailed &&
      capturedSelfiePath == null;

  bool get canRetry =>
      !isCapturing &&
      (snapshot.isFailed ||
          cameraStatus == FaceCameraStatus.permissionDenied ||
          cameraStatus == FaceCameraStatus.unavailable ||
          cameraStatus == FaceCameraStatus.error);

  LiveFaceVerificationState copyWith({
    FaceCameraStatus? cameraStatus,
    CameraController? cameraController,
    LivenessSnapshot? snapshot,
    bool? isCapturing,
    String? capturedSelfiePath,
    String? errorMessage,
    bool clearCamera = false,
    bool clearError = false,
  }) {
    return LiveFaceVerificationState(
      cameraStatus: cameraStatus ?? this.cameraStatus,
      cameraController:
          clearCamera ? null : cameraController ?? this.cameraController,
      snapshot: snapshot ?? this.snapshot,
      isCapturing: isCapturing ?? this.isCapturing,
      capturedSelfiePath: capturedSelfiePath ?? this.capturedSelfiePath,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

/// Runs the on-device liveness challenge with the front camera.
class LiveFaceVerificationController
    extends StateNotifier<LiveFaceVerificationState> {
  LiveFaceVerificationController(
    this._camera, {
    LivenessChallenge? challenge,
  })  : _challenge = challenge ?? LivenessChallenge(),
        super(const LiveFaceVerificationState());

  final FaceLivenessCamera _camera;
  final LivenessChallenge _challenge;
  bool _starting = false;
  bool _disposed = false;

  /// Opens the camera (prompting for permission) and starts the challenge.
  Future<void> start() async {
    if (_starting || _disposed) return;
    _starting = true;
    _challenge.reset();
    state = const LiveFaceVerificationState();

    try {
      await _camera.initialize();
      if (_disposed) return;
      state = state.copyWith(
        cameraStatus: FaceCameraStatus.ready,
        cameraController: _camera.controller,
        clearError: true,
      );
      await _startAnalysis();
    } on FaceCameraFailure catch (failure) {
      if (_disposed) return;
      state = state.copyWith(
        cameraStatus: switch (failure.kind) {
          FaceCameraFailureKind.permissionDenied =>
            FaceCameraStatus.permissionDenied,
          FaceCameraFailureKind.unavailable => FaceCameraStatus.unavailable,
          FaceCameraFailureKind.failed => FaceCameraStatus.error,
        },
        clearCamera: true,
        errorMessage: failure.message,
      );
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        cameraStatus: FaceCameraStatus.error,
        clearCamera: true,
        errorMessage: 'Unable to start the camera. Please try again.',
      );
    } finally {
      _starting = false;
    }
  }

  /// Restarts the challenge (re-opening the camera when needed).
  Future<void> retry() async {
    if (_disposed) return;
    if (!_camera.isInitialized) {
      await start();
      return;
    }
    _challenge.reset();
    state = state.copyWith(
      snapshot: _challenge.snapshot,
      isCapturing: false,
      clearError: true,
    );
    await _startAnalysis();
  }

  /// Releases the camera when the app goes to the background.
  Future<void> pause() async {
    if (_disposed || _starting || !_camera.isInitialized) return;
    if (state.isCapturing || state.capturedSelfiePath != null) return;
    state = state.copyWith(
      cameraStatus: FaceCameraStatus.paused,
      clearCamera: true,
    );
    await _camera.disposeCamera();
  }

  /// Re-opens the camera after [pause] (restarting the challenge).
  Future<void> resume() async {
    if (_disposed || state.cameraStatus != FaceCameraStatus.paused) return;
    await start();
  }

  Future<void> _startAnalysis() async {
    try {
      await _camera.startAnalysis(_onFrame, onError: _onAnalysisError);
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        cameraStatus: FaceCameraStatus.error,
        errorMessage: 'Unable to analyse the camera feed. Please try again.',
      );
    }
  }

  void _onAnalysisError(Object error) {
    // Transient ML Kit errors on single frames are ignored; the next frame
    // is analysed normally and the overall timeout still applies.
  }

  void _onFrame(LivenessFrame frame) {
    if (_disposed || state.isCapturing || state.capturedSelfiePath != null) {
      return;
    }
    final snapshot = _challenge.process(frame);
    state = state.copyWith(snapshot: snapshot);

    if (snapshot.isCompleted) {
      _capture();
    } else if (snapshot.isFailed) {
      _camera.stopAnalysis();
    }
  }

  Future<void> _capture() async {
    state = state.copyWith(isCapturing: true);
    try {
      final path = await _camera.takePicture();
      if (_disposed) return;
      state = state.copyWith(isCapturing: false, capturedSelfiePath: path);
    } on FaceRegistrationFailure catch (failure) {
      if (_disposed) return;
      _markCaptureFailed(failure.message);
    } catch (_) {
      if (_disposed) return;
      _markCaptureFailed('Could not capture your selfie. Please try again.');
    }
  }

  void _markCaptureFailed(String message) {
    _challenge.reset();
    state = state.copyWith(
      isCapturing: false,
      snapshot: const LivenessSnapshot(
        step: LivenessStep.failed,
        failure: LivenessFailure.captureFailed,
      ),
      errorMessage: message,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _camera.close();
    super.dispose();
  }
}

final faceLivenessCameraProvider =
    Provider.autoDispose<FaceLivenessCamera>((ref) => FaceLivenessCamera());

final liveFaceVerificationControllerProvider = StateNotifierProvider
    .autoDispose<LiveFaceVerificationController, LiveFaceVerificationState>(
  (ref) => LiveFaceVerificationController(
    ref.watch(faceLivenessCameraProvider),
  ),
);
