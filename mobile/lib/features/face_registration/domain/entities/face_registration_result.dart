/// A liveness selfie that passed the on-device checks.
class FaceRegistrationResult {
  const FaceRegistrationResult({
    required this.selfiePath,
    required this.capturedAt,
  });

  /// Local path of the captured selfie (uploaded later for admin review).
  final String selfiePath;
  final DateTime capturedAt;
}
