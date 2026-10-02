import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../domain/entities/face_registration_result.dart';
import '../domain/failures/face_registration_failure.dart';
import '../domain/repositories/face_registration_repository.dart';

/// Validates the captured liveness selfie with on-device ML Kit face detection.
class MlKitFaceRegistrationRepository implements FaceRegistrationRepository {
  MlKitFaceRegistrationRepository({FaceDetector? detector})
      : _detector = detector ??
            FaceDetector(
              options: FaceDetectorOptions(
                performanceMode: FaceDetectorMode.accurate,
                minFaceSize: 0.15,
              ),
            );

  final FaceDetector _detector;

  @override
  Future<FaceRegistrationResult> validateSelfie(String selfiePath) async {
    if (!await File(selfiePath).exists()) {
      throw const FaceRegistrationFailure(
        'Your selfie is no longer available. Please repeat the liveness check.',
      );
    }

    final List<Face> faces;
    try {
      faces = await _detector.processImage(InputImage.fromFilePath(selfiePath));
    } catch (_) {
      throw const FaceRegistrationFailure(
        'Could not analyse your selfie. Please repeat the liveness check.',
      );
    }

    if (faces.isEmpty) {
      throw const FaceRegistrationFailure(
        'No face was found in the captured selfie. Please try again in good '
        'lighting.',
      );
    }
    if (faces.length > 1) {
      throw const FaceRegistrationFailure(
        'More than one face was found in the selfie. Make sure only you are '
        'in the frame.',
      );
    }

    return FaceRegistrationResult(
      selfiePath: selfiePath,
      capturedAt: DateTime.now(),
    );
  }

  Future<void> close() => _detector.close();
}
