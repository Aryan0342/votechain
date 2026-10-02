import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/face_registration/domain/liveness/liveness_challenge.dart';

/// Builds synthetic per-frame face measurements for the state machine.
class _Script {
  _Script(this.challenge);

  final LivenessChallenge challenge;
  Duration _now = Duration.zero;
  static const _step = Duration(milliseconds: 100);

  LivenessSnapshot frame(List<FaceMeasurement> faces, {Duration? advance}) {
    _now += advance ?? _step;
    return challenge.process(LivenessFrame(faces: faces, timestamp: _now));
  }

  LivenessSnapshot face({
    double cx = 0.5,
    double cy = 0.5,
    double width = 0.45,
    double eyes = 0.95,
    double yaw = 0,
    int? trackingId = 1,
    Duration? advance,
  }) {
    return frame(
      [
        FaceMeasurement(
          centerX: cx,
          centerY: cy,
          widthFraction: width,
          leftEyeOpenProbability: eyes,
          rightEyeOpenProbability: eyes,
          yawDegrees: yaw,
          trackingId: trackingId,
        ),
      ],
      advance: advance,
    );
  }

  LivenessSnapshot positioned() {
    late LivenessSnapshot s;
    for (var i = 0; i < 3; i++) {
      s = face();
    }
    return s;
  }

  LivenessSnapshot blink() {
    face(eyes: 0.1);
    face(eyes: 0.05);
    return face(eyes: 0.9);
  }

  LivenessSnapshot turns() {
    face(yaw: 10);
    face(yaw: 25);
    face(yaw: 5);
    return face(yaw: -27);
  }
}

void main() {
  late LivenessChallenge challenge;
  late _Script script;

  setUp(() {
    challenge = LivenessChallenge();
    script = _Script(challenge);
  });

  test('happy path: position → blink → turn both ways → centre', () {
    expect(script.positioned().step, LivenessStep.blink);
    expect(script.blink().step, LivenessStep.turnHead);

    final afterLeft = script.face(yaw: 24);
    expect(afterLeft.step, LivenessStep.turnHead);
    expect(afterLeft.completedTurns, {HeadTurnSide.left});
    expect(afterLeft.pendingTurn, HeadTurnSide.right);

    final afterRight = script.face(yaw: -24);
    expect(afterRight.step, LivenessStep.returnToCenter);

    expect(script.face(yaw: -15).step, LivenessStep.returnToCenter);
    final done = script.face(yaw: 3);
    expect(done.step, LivenessStep.completed);
    expect(done.isCompleted, isTrue);
    expect(done.progress, 1);
  });

  test('turns can be completed in either order', () {
    script.positioned();
    script.blink();
    script.face(yaw: -30);
    expect(challenge.snapshot.pendingTurn, HeadTurnSide.left);
    expect(script.face(yaw: 30).step, LivenessStep.returnToCenter);
  });

  test('requires a stable, centred, well-sized face before starting', () {
    expect(script.face(cx: 0.9).hint, LivenessHint.centerFace);
    expect(script.face(width: 0.1).hint, LivenessHint.moveCloser);
    expect(script.face(width: 0.95).hint, LivenessHint.moveBack);
    expect(script.face(yaw: 30).hint, LivenessHint.lookStraight);
    expect(script.frame(const []).hint, LivenessHint.noFace);

    script.face();
    expect(script.face().step, LivenessStep.positionFace);
    expect(script.face().step, LivenessStep.blink);
  });

  test('blink needs eyes to close and then reopen', () {
    script.positioned();

    // Eyes only half-closed: not a blink.
    script.face(eyes: 0.5);
    expect(script.face(eyes: 0.95).step, LivenessStep.blink);

    // Closed but not yet reopened enough.
    script.face(eyes: 0.2);
    expect(script.face(eyes: 0.6).step, LivenessStep.blink);
    expect(script.face(eyes: 0.8).step, LivenessStep.turnHead);
  });

  test('missing eye probabilities never satisfy the blink', () {
    script.positioned();
    for (var i = 0; i < 5; i++) {
      final s = script.frame(const [
        FaceMeasurement(centerX: 0.5, centerY: 0.5, widthFraction: 0.4),
      ]);
      expect(s.step, LivenessStep.blink);
    }
  });

  test('small head movements do not count as turns', () {
    script.positioned();
    script.blink();
    script.face(yaw: 15);
    script.face(yaw: -15);
    expect(challenge.snapshot.step, LivenessStep.turnHead);
    expect(challenge.snapshot.completedTurns, isEmpty);
  });

  test('a still photo (no blink) eventually times out', () {
    script.positioned();
    LivenessSnapshot s = challenge.snapshot;
    for (var i = 0; i < 40 && !s.isFailed; i++) {
      s = script.face(advance: const Duration(seconds: 1));
    }
    expect(s.isFailed, isTrue);
    expect(s.failure, LivenessFailure.timeout);
  });

  test('multiple faces while positioning only shows a hint', () {
    final s = script.frame(const [
      FaceMeasurement(centerX: 0.3, centerY: 0.5, widthFraction: 0.3),
      FaceMeasurement(centerX: 0.7, centerY: 0.5, widthFraction: 0.3),
    ]);
    expect(s.step, LivenessStep.positionFace);
    expect(s.hint, LivenessHint.multipleFaces);
    expect(s.isFailed, isFalse);
  });

  test('multiple faces during the challenge fails', () {
    script.positioned();
    script.blink();
    final s = script.frame(const [
      FaceMeasurement(centerX: 0.3, centerY: 0.5, widthFraction: 0.3),
      FaceMeasurement(centerX: 0.7, centerY: 0.5, widthFraction: 0.3),
    ]);
    expect(s.isFailed, isTrue);
    expect(s.failure, LivenessFailure.multipleFaces);
  });

  test('brief face loss is tolerated, long loss fails', () {
    script.positioned();
    expect(script.frame(const []).isFailed, isFalse);
    expect(script.frame(const []).hint, LivenessHint.noFace);
    expect(script.face(eyes: 0.1).step, LivenessStep.blink);

    final s = script.frame(const [], advance: const Duration(seconds: 2));
    expect(s.isFailed, isTrue);
    expect(s.failure, LivenessFailure.noFace);
  });

  test('a different tracked face mid-challenge fails', () {
    script.positioned();
    final s = script.face(trackingId: 2);
    expect(s.isFailed, isTrue);
    expect(s.failure, LivenessFailure.faceChanged);
  });

  test('return to centre requires framing, straight gaze and open eyes', () {
    script.positioned();
    script.blink();
    script.turns();
    expect(challenge.snapshot.step, LivenessStep.returnToCenter);

    expect(script.face(cx: 0.85).hint, LivenessHint.centerFace);
    expect(script.face(eyes: 0.2).step, LivenessStep.returnToCenter);
    expect(script.face(yaw: 12).hint, LivenessHint.lookStraight);
    expect(script.face().step, LivenessStep.completed);
  });

  test('failed and completed states are terminal until reset', () {
    script.positioned();
    script.face(trackingId: 99);
    expect(challenge.snapshot.isFailed, isTrue);
    expect(script.face().isFailed, isTrue);

    challenge.reset();
    expect(challenge.snapshot.step, LivenessStep.positionFace);
    expect(script.positioned().step, LivenessStep.blink);
  });

  test('timeout counts from the first frame after reset', () {
    script.positioned();
    script.frame(const [], advance: const Duration(seconds: 31));
    expect(challenge.snapshot.failure, LivenessFailure.timeout);

    challenge.reset();
    expect(script.positioned().step, LivenessStep.blink);
  });

  test('isStepDone and progress track the challenge', () {
    expect(challenge.snapshot.isStepDone(LivenessStep.positionFace), isFalse);
    script.positioned();
    expect(challenge.snapshot.isStepDone(LivenessStep.positionFace), isTrue);
    expect(challenge.snapshot.isStepDone(LivenessStep.blink), isFalse);
    expect(challenge.snapshot.progress, closeTo(0.25, 1e-9));
    script.blink();
    expect(challenge.snapshot.isStepDone(LivenessStep.blink), isTrue);
  });
}
