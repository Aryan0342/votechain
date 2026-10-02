import '../entities/face_registration_result.dart';

/// Contract for validating the liveness selfie captured on-device.
abstract interface class FaceRegistrationRepository {
  /// Confirms the still selfie at [selfiePath] contains exactly one face.
  ///
  /// Throws a `FaceRegistrationFailure` with a readable message otherwise.
  Future<FaceRegistrationResult> validateSelfie(String selfiePath);
}
