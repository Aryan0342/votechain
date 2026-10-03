# -*- coding: utf-8 -*-
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from convlib import ERRORS, L10N, ensure_import, read, sub, write  # noqa: E402

# ---- three plain Text() widgets that showed raw (English) error messages ----
for path, old in (
    ('features/face_registration/presentation/pages/face_verification_complete_page.dart',
     "                    Text(\n                      verificationState.errorMessage!,"),
    ('features/verification/presentation/pages/review_extracted_info_page.dart',
     "                    Text(\n                      state.errorMessage!,"),
    ('features/verification/presentation/pages/upload_cnic_page.dart',
     "                    Text(\n                      state.errorMessage!,"),
):
    s = read(path)
    new = old.replace('errorMessage!,', 'errorMessage!,').replace(
        'Text(\n                      ', 'Text(\n                      context.localize(').replace(
        'errorMessage!,', 'errorMessage!),')
    s = sub(s, old, new)
    s = ensure_import(s, path, ERRORS)
    write(path, s)

# ---- liveness prompts --------------------------------------------------------
p = 'features/face_registration/presentation/liveness_messages.dart'
write(p, """import '../../../l10n/error_messages.dart';
import '../../../l10n/l10n.dart';
import '../domain/liveness/liveness_challenge.dart';
import 'providers/live_face_verification_controller.dart';

/// User-facing instruction for the current liveness state.
String livenessInstruction(AppLocalizations l10n, LiveFaceVerificationState state) {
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
String? livenessErrorMessage(AppLocalizations l10n, LiveFaceVerificationState state) {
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
""")

p = 'features/face_registration/presentation/pages/live_face_verification_page.dart'
s = read(p)
s = sub(s, "livenessErrorMessage(state)", "livenessErrorMessage(context.l10n, state)")
s = sub(s, "livenessInstruction(state)", "livenessInstruction(context.l10n, state)")
write(p, s)
print('face manual done')
