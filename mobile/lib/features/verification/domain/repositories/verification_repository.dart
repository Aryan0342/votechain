import '../entities/cnic_extraction.dart';
import '../entities/verification_documents.dart';
import '../entities/verification_status_result.dart';

/// Contract for verification submit/status API access.
abstract interface class VerificationRepository {
  /// Checks that the CNIC is not already registered to another account
  /// before the voter goes on to the face step.
  Future<void> submitForAdminReview(CnicExtraction extraction);

  /// Submits the completed verification package after face registration.
  Future<VerificationStatusResult> submitVerification(
    VerificationSubmission submission,
  );

  /// Prepares (downscales / compresses) and uploads the given local images.
  ///
  /// [onStage] reports preparing → uploading; [onProgress] reports upload
  /// progress 0…1.
  Future<VerificationDocumentsStatus> uploadDocuments(
    VerificationDocumentFiles files, {
    void Function(VerificationUploadStage stage)? onStage,
    void Function(double progress)? onProgress,
  });

  /// Fetches which documents the backend currently holds.
  Future<VerificationDocumentsStatus> getDocuments();

  /// Fetches the authenticated user's verification status.
  Future<VerificationStatusResult> getVerificationStatus();
}
