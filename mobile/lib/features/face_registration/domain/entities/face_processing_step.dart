/// Steps shown on the face processing screen after the liveness check.
enum FaceProcessingStep {
  /// Face detection on the captured still selfie.
  faceDetected,

  /// Downscaling / compressing CNIC photos and selfie on-device.
  optimizingImages,

  /// Uploading CNIC front, back and selfie to the backend.
  uploadingDocuments,

  /// Everything uploaded; ready to submit for admin review.
  complete,
}
