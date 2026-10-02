/// Pure-Dart liveness challenge state machine.
///
/// It consumes per-frame face measurements (produced on-device by ML Kit face
/// detection) and walks the user through: position face → blink → turn head
/// both ways → return to centre. It has no camera / ML Kit / Flutter
/// dependencies so it can be unit-tested with synthetic measurements.
///
/// This is a liveness check (a real person is in front of the camera), not
/// face matching against the CNIC photo.
library;

/// One detected face in a camera frame, normalised to the upright frame.
class FaceMeasurement {
  const FaceMeasurement({
    required this.centerX,
    required this.centerY,
    required this.widthFraction,
    this.leftEyeOpenProbability,
    this.rightEyeOpenProbability,
    this.yawDegrees,
    this.trackingId,
  });

  /// Horizontal face centre, 0 (left edge) … 1 (right edge).
  final double centerX;

  /// Vertical face centre, 0 (top edge) … 1 (bottom edge).
  final double centerY;

  /// Face bounding-box width divided by the frame width.
  final double widthFraction;

  final double? leftEyeOpenProbability;
  final double? rightEyeOpenProbability;

  /// Head yaw from the user's own perspective, in degrees.
  ///
  /// Positive = the user turned their head to their left, negative = to their
  /// right. Camera-specific sign conventions are resolved before this point.
  final double? yawDegrees;

  /// ML Kit tracking id, stable while the same face stays in view.
  final int? trackingId;
}

/// Detection result for one analysed camera frame.
class LivenessFrame {
  const LivenessFrame({required this.faces, required this.timestamp});

  final List<FaceMeasurement> faces;

  /// Time since analysis started (monotonic).
  final Duration timestamp;
}

/// Ordered steps of the liveness challenge.
enum LivenessStep {
  positionFace,
  blink,
  turnHead,
  returnToCenter,
  completed,
  failed,
}

/// Head-turn directions, from the user's perspective.
enum HeadTurnSide { left, right }

/// Why a liveness attempt failed (user can retry).
enum LivenessFailure {
  /// Face left the frame for too long during the challenge.
  noFace,

  /// More than one face appeared during the challenge.
  multipleFaces,

  /// A different face (new tracking id) appeared mid-challenge.
  faceChanged,

  /// The challenge was not completed in time.
  timeout,

  /// The challenge passed but the still selfie could not be captured.
  captureFailed,
}

/// Live guidance for the current frame.
enum LivenessHint {
  none,
  noFace,
  multipleFaces,
  moveCloser,
  moveBack,
  centerFace,
  lookStraight,
}

/// Tunable thresholds for the challenge.
class LivenessThresholds {
  const LivenessThresholds({
    this.eyeClosedProbability = 0.3,
    this.eyeOpenProbability = 0.7,
    this.turnYawDegrees = 20,
    this.centeredYawDegrees = 10,
    this.positioningYawDegrees = 15,
    this.maxHorizontalOffset = 0.2,
    this.maxVerticalOffset = 0.25,
    this.minFaceWidthFraction = 0.25,
    this.maxFaceWidthFraction = 0.85,
    this.stableFramesRequired = 3,
    this.faceLostGrace = const Duration(milliseconds: 1500),
    this.timeout = const Duration(seconds: 30),
  });

  /// Both eyes below this probability count as "closed".
  final double eyeClosedProbability;

  /// Both eyes above this probability count as "open".
  final double eyeOpenProbability;

  /// |yaw| needed to register a head turn.
  final double turnYawDegrees;

  /// |yaw| allowed when returning to centre before capture.
  final double centeredYawDegrees;

  /// |yaw| allowed while positioning the face.
  final double positioningYawDegrees;

  /// Max |centerX - 0.5| for a centred face.
  final double maxHorizontalOffset;

  /// Max |centerY - 0.5| for a centred face.
  final double maxVerticalOffset;

  final double minFaceWidthFraction;
  final double maxFaceWidthFraction;

  /// Consecutive well-framed frames required before the challenge starts.
  final int stableFramesRequired;

  /// How long the face may disappear mid-challenge before failing.
  final Duration faceLostGrace;

  /// Total time allowed from the first analysed frame.
  final Duration timeout;
}

/// Immutable view of the challenge state for the UI.
class LivenessSnapshot {
  const LivenessSnapshot({
    this.step = LivenessStep.positionFace,
    this.hint = LivenessHint.none,
    this.completedTurns = const {},
    this.failure,
  });

  final LivenessStep step;
  final LivenessHint hint;
  final Set<HeadTurnSide> completedTurns;
  final LivenessFailure? failure;

  bool get isCompleted => step == LivenessStep.completed;
  bool get isFailed => step == LivenessStep.failed;

  /// True once the face was positioned and the challenge actually started.
  bool get isFacePositioned => step.index > LivenessStep.positionFace.index;

  /// The head-turn direction still required, if any.
  HeadTurnSide? get pendingTurn {
    if (!completedTurns.contains(HeadTurnSide.left)) return HeadTurnSide.left;
    if (!completedTurns.contains(HeadTurnSide.right)) return HeadTurnSide.right;
    return null;
  }

  /// Overall challenge progress 0…1.
  double get progress {
    switch (step) {
      case LivenessStep.positionFace:
      case LivenessStep.failed:
        return 0;
      case LivenessStep.blink:
        return 0.25;
      case LivenessStep.turnHead:
        return 0.5 + completedTurns.length * 0.15;
      case LivenessStep.returnToCenter:
        return 0.85;
      case LivenessStep.completed:
        return 1;
    }
  }

  /// Whether [target] is already done.
  bool isStepDone(LivenessStep target) {
    if (isFailed) return false;
    return step.index > target.index;
  }
}

/// Liveness state machine. Feed it frames with [process].
class LivenessChallenge {
  LivenessChallenge({this.thresholds = const LivenessThresholds()});

  final LivenessThresholds thresholds;

  LivenessSnapshot _snapshot = const LivenessSnapshot();
  Duration? _startedAt;
  Duration? _lastFaceSeenAt;
  int? _trackingId;
  int _stableFrames = 0;
  bool _eyesClosedSeen = false;

  LivenessSnapshot get snapshot => _snapshot;

  /// Restarts the challenge from the beginning.
  void reset() {
    _snapshot = const LivenessSnapshot();
    _startedAt = null;
    _lastFaceSeenAt = null;
    _trackingId = null;
    _stableFrames = 0;
    _eyesClosedSeen = false;
  }

  /// Advances the state machine with one analysed frame.
  LivenessSnapshot process(LivenessFrame frame) {
    final step = _snapshot.step;
    if (step == LivenessStep.completed || step == LivenessStep.failed) {
      return _snapshot;
    }

    final startedAt = _startedAt ??= frame.timestamp;
    if (frame.timestamp - startedAt > thresholds.timeout) {
      return _fail(LivenessFailure.timeout);
    }

    final inChallenge = step != LivenessStep.positionFace;

    if (frame.faces.length > 1) {
      if (inChallenge) return _fail(LivenessFailure.multipleFaces);
      _stableFrames = 0;
      return _update(hint: LivenessHint.multipleFaces);
    }

    if (frame.faces.isEmpty) {
      if (inChallenge) {
        final lastSeen = _lastFaceSeenAt ?? frame.timestamp;
        if (frame.timestamp - lastSeen > thresholds.faceLostGrace) {
          return _fail(LivenessFailure.noFace);
        }
      }
      _stableFrames = 0;
      return _update(hint: LivenessHint.noFace);
    }

    final face = frame.faces.single;
    _lastFaceSeenAt = frame.timestamp;

    if (inChallenge) {
      final expected = _trackingId;
      final current = face.trackingId;
      if (expected != null && current != null && expected != current) {
        return _fail(LivenessFailure.faceChanged);
      }
      _trackingId ??= current;
    }

    switch (step) {
      case LivenessStep.positionFace:
        return _handlePositioning(face);
      case LivenessStep.blink:
        return _handleBlink(face);
      case LivenessStep.turnHead:
        return _handleTurn(face);
      case LivenessStep.returnToCenter:
        return _handleReturnToCenter(face);
      case LivenessStep.completed:
      case LivenessStep.failed:
        return _snapshot;
    }
  }

  LivenessSnapshot _handlePositioning(FaceMeasurement face) {
    final framingHint = _framingHint(face);
    final yaw = face.yawDegrees;
    final hint = framingHint != LivenessHint.none
        ? framingHint
        : (yaw != null && yaw.abs() > thresholds.positioningYawDegrees)
            ? LivenessHint.lookStraight
            : LivenessHint.none;

    if (hint != LivenessHint.none) {
      _stableFrames = 0;
      return _update(hint: hint);
    }

    _stableFrames++;
    if (_stableFrames < thresholds.stableFramesRequired) {
      return _update(hint: LivenessHint.none);
    }

    _trackingId = face.trackingId;
    _eyesClosedSeen = false;
    return _update(step: LivenessStep.blink, hint: LivenessHint.none);
  }

  LivenessSnapshot _handleBlink(FaceMeasurement face) {
    final left = face.leftEyeOpenProbability;
    final right = face.rightEyeOpenProbability;
    if (left == null || right == null) {
      return _update(hint: LivenessHint.none);
    }

    if (left < thresholds.eyeClosedProbability &&
        right < thresholds.eyeClosedProbability) {
      _eyesClosedSeen = true;
    } else if (_eyesClosedSeen &&
        left > thresholds.eyeOpenProbability &&
        right > thresholds.eyeOpenProbability) {
      return _update(step: LivenessStep.turnHead, hint: LivenessHint.none);
    }
    return _update(hint: LivenessHint.none);
  }

  LivenessSnapshot _handleTurn(FaceMeasurement face) {
    final yaw = face.yawDegrees;
    if (yaw == null) return _update(hint: LivenessHint.none);

    final turns = Set<HeadTurnSide>.from(_snapshot.completedTurns);
    if (yaw >= thresholds.turnYawDegrees) turns.add(HeadTurnSide.left);
    if (yaw <= -thresholds.turnYawDegrees) turns.add(HeadTurnSide.right);

    if (turns.length == HeadTurnSide.values.length) {
      return _update(
        step: LivenessStep.returnToCenter,
        completedTurns: turns,
        hint: LivenessHint.none,
      );
    }
    return _update(completedTurns: turns, hint: LivenessHint.none);
  }

  LivenessSnapshot _handleReturnToCenter(FaceMeasurement face) {
    final framingHint = _framingHint(face);
    if (framingHint != LivenessHint.none) {
      return _update(hint: framingHint);
    }

    final yaw = face.yawDegrees;
    if (yaw == null || yaw.abs() > thresholds.centeredYawDegrees) {
      return _update(hint: LivenessHint.lookStraight);
    }

    final left = face.leftEyeOpenProbability;
    final right = face.rightEyeOpenProbability;
    final eyesOpen = left == null ||
        right == null ||
        (left > thresholds.eyeOpenProbability &&
            right > thresholds.eyeOpenProbability);
    if (!eyesOpen) return _update(hint: LivenessHint.lookStraight);

    return _update(step: LivenessStep.completed, hint: LivenessHint.none);
  }

  LivenessHint _framingHint(FaceMeasurement face) {
    if (face.widthFraction < thresholds.minFaceWidthFraction) {
      return LivenessHint.moveCloser;
    }
    if (face.widthFraction > thresholds.maxFaceWidthFraction) {
      return LivenessHint.moveBack;
    }
    if ((face.centerX - 0.5).abs() > thresholds.maxHorizontalOffset ||
        (face.centerY - 0.5).abs() > thresholds.maxVerticalOffset) {
      return LivenessHint.centerFace;
    }
    return LivenessHint.none;
  }

  LivenessSnapshot _fail(LivenessFailure failure) {
    _snapshot = LivenessSnapshot(
      step: LivenessStep.failed,
      completedTurns: _snapshot.completedTurns,
      failure: failure,
    );
    return _snapshot;
  }

  LivenessSnapshot _update({
    LivenessStep? step,
    LivenessHint? hint,
    Set<HeadTurnSide>? completedTurns,
  }) {
    _snapshot = LivenessSnapshot(
      step: step ?? _snapshot.step,
      hint: hint ?? _snapshot.hint,
      completedTurns: completedTurns ?? _snapshot.completedTurns,
    );
    return _snapshot;
  }
}
