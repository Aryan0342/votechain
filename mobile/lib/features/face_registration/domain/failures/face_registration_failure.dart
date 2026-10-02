/// Face registration / liveness failure with a user-readable [message].
class FaceRegistrationFailure implements Exception {
  const FaceRegistrationFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Why the front camera could not be opened.
enum FaceCameraFailureKind { permissionDenied, unavailable, failed }

/// Camera start-up failure for the liveness check.
class FaceCameraFailure extends FaceRegistrationFailure {
  const FaceCameraFailure(this.kind, super.message);

  final FaceCameraFailureKind kind;
}
