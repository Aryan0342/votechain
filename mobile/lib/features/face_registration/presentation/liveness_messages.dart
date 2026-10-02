import '../domain/liveness/liveness_challenge.dart';
import 'providers/live_face_verification_controller.dart';

/// User-facing instruction for the current liveness state.
String livenessInstruction(LiveFaceVerificationState state) {
  switch (state.cameraStatus) {
    case FaceCameraStatus.initializing:
    case FaceCameraStatus.paused:
      return 'Starting camera...';
    case FaceCameraStatus.permissionDenied:
      return 'Camera access needed';
    case FaceCameraStatus.unavailable:
    case FaceCameraStatus.error:
      return 'Camera unavailable';
    case FaceCameraStatus.ready:
      break;
  }

  if (state.isCapturing) return 'Hold still — capturing selfie...';
  if (state.capturedSelfiePath != null) return 'Liveness check passed';

  final snapshot = state.snapshot;
  if (snapshot.isFailed) return 'Check not completed';

  final hint = _hintMessage(snapshot.hint);
  switch (snapshot.step) {
    case LivenessStep.positionFace:
      return hint ?? 'Position your face inside the oval';
    case LivenessStep.blink:
      return hint ?? 'Blink your eyes';
    case LivenessStep.turnHead:
      if (hint != null) return hint;
      return switch (snapshot.pendingTurn) {
        HeadTurnSide.left => snapshot.completedTurns.isEmpty
            ? 'Slowly turn your head to the left'
            : 'Now turn your head to the left',
        HeadTurnSide.right => snapshot.completedTurns.isEmpty
            ? 'Slowly turn your head to the right'
            : 'Now turn your head to the right',
        null => 'Look straight at the camera',
      };
    case LivenessStep.returnToCenter:
      return hint ?? 'Look straight at the camera';
    case LivenessStep.completed:
      return 'Hold still — capturing selfie...';
    case LivenessStep.failed:
      return 'Check not completed';
  }
}

String? _hintMessage(LivenessHint hint) {
  switch (hint) {
    case LivenessHint.none:
      return null;
    case LivenessHint.noFace:
      return 'Position your face inside the frame';
    case LivenessHint.multipleFaces:
      return 'Only one person should be in the frame';
    case LivenessHint.moveCloser:
      return 'Move a little closer';
    case LivenessHint.moveBack:
      return 'Move a little further away';
    case LivenessHint.centerFace:
      return 'Center your face in the frame';
    case LivenessHint.lookStraight:
      return 'Look straight at the camera';
  }
}

/// Explanation shown when an attempt fails or the camera cannot start.
String? livenessErrorMessage(LiveFaceVerificationState state) {
  if (state.errorMessage != null) return state.errorMessage;
  switch (state.snapshot.failure) {
    case null:
      return null;
    case LivenessFailure.noFace:
      return 'Your face left the frame. Keep your face inside the oval and '
          'try again.';
    case LivenessFailure.multipleFaces:
      return 'More than one face was detected. Make sure only you are in '
          'front of the camera and try again.';
    case LivenessFailure.faceChanged:
      return 'A different face was detected during the check. Please try '
          'again.';
    case LivenessFailure.timeout:
      return 'The liveness check timed out. Find good lighting, follow the '
          'instructions and try again.';
    case LivenessFailure.captureFailed:
      return 'Could not capture your selfie. Please try again.';
  }
}
