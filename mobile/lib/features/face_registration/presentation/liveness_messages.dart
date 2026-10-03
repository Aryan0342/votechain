import '../../../l10n/error_messages.dart';
import '../../../l10n/l10n.dart';
import '../domain/liveness/liveness_challenge.dart';
import 'providers/live_face_verification_controller.dart';

/// User-facing instruction for the current liveness state.
String livenessInstruction(
    AppLocalizations l10n, LiveFaceVerificationState state) {
  switch (state.cameraStatus) {
    case FaceCameraStatus.initializing:
    case FaceCameraStatus.paused:
      return l10n.liveStarting;
    case FaceCameraStatus.permissionDenied:
      return l10n.liveCameraNeeded;
    case FaceCameraStatus.unavailable:
    case FaceCameraStatus.error:
      return l10n.liveCameraUnavailable;
    case FaceCameraStatus.ready:
      break;
  }

  if (state.isCapturing) return l10n.liveHoldStill;
  if (state.capturedSelfiePath != null) return l10n.livePassed;

  final snapshot = state.snapshot;
  if (snapshot.isFailed) return l10n.liveNotCompleted;

  final hint = _hintMessage(l10n, snapshot.hint);
  switch (snapshot.step) {
    case LivenessStep.positionFace:
      return hint ?? l10n.livePositionOval;
    case LivenessStep.blink:
      return hint ?? l10n.liveStepBlink;
    case LivenessStep.turnHead:
      if (hint != null) return hint;
      return switch (snapshot.pendingTurn) {
        HeadTurnSide.left => snapshot.completedTurns.isEmpty
            ? l10n.liveTurnLeftSlow
            : l10n.liveTurnLeftNow,
        HeadTurnSide.right => snapshot.completedTurns.isEmpty
            ? l10n.liveTurnRightSlow
            : l10n.liveTurnRightNow,
        null => l10n.liveLookStraight,
      };
    case LivenessStep.returnToCenter:
      return hint ?? l10n.liveLookStraight;
    case LivenessStep.completed:
      return l10n.liveHoldStill;
    case LivenessStep.failed:
      return l10n.liveNotCompleted;
  }
}

String? _hintMessage(AppLocalizations l10n, LivenessHint hint) {
  switch (hint) {
    case LivenessHint.none:
      return null;
    case LivenessHint.noFace:
      return l10n.liveHintNoFace;
    case LivenessHint.multipleFaces:
      return l10n.liveHintMultiple;
    case LivenessHint.moveCloser:
      return l10n.liveHintCloser;
    case LivenessHint.moveBack:
      return l10n.liveHintBack;
    case LivenessHint.centerFace:
      return l10n.liveHintCenter;
    case LivenessHint.lookStraight:
      return l10n.liveLookStraight;
  }
}

/// Explanation shown when an attempt fails or the camera cannot start.
String? livenessErrorMessage(
    AppLocalizations l10n, LiveFaceVerificationState state) {
  final raw = state.errorMessage;
  if (raw != null) return localizeMessage(l10n, raw);

  switch (state.snapshot.failure) {
    case null:
      return null;
    case LivenessFailure.noFace:
      return l10n.liveFailNoFace;
    case LivenessFailure.multipleFaces:
      return l10n.liveFailMultiple;
    case LivenessFailure.faceChanged:
      return l10n.liveFailChanged;
    case LivenessFailure.timeout:
      return l10n.liveFailTimeout;
    case LivenessFailure.captureFailed:
      return l10n.errCaptureFailed;
  }
}
