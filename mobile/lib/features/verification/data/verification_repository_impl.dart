import 'dart:typed_data';

import '../domain/entities/cnic_extraction.dart';
import '../domain/entities/verification_documents.dart';
import '../domain/entities/verification_status_result.dart';
import '../domain/failures/verification_failure.dart';
import '../domain/repositories/verification_repository.dart';
import 'verification_image_preparer.dart';
import 'verification_remote_data_source.dart';

/// Verification repository for documents/submit/status backend APIs.
class VerificationRepositoryImpl implements VerificationRepository {
  VerificationRepositoryImpl({
    required VerificationRemoteDataSource remoteDataSource,
    VerificationImagePreparer imagePreparer = const VerificationImagePreparer(),
  })  : _remoteDataSource = remoteDataSource,
        _imagePreparer = imagePreparer;

  final VerificationRemoteDataSource _remoteDataSource;
  final VerificationImagePreparer _imagePreparer;

  @override
  Future<void> submitForAdminReview(CnicExtraction extraction) async {
    try {
      await _remoteDataSource.checkCnic(extraction.cnicNumber);
    } catch (error) {
      throw VerificationRemoteDataSource.mapException(error);
    }
  }

  @override
  Future<VerificationDocumentsStatus> uploadDocuments(
    VerificationDocumentFiles files, {
    void Function(VerificationUploadStage stage)? onStage,
    void Function(double progress)? onProgress,
  }) async {
    final paths = files.asMap;
    if (paths.isEmpty) {
      throw const VerificationFailure('No verification photos to upload.');
    }

    onStage?.call(VerificationUploadStage.preparing);
    final prepared = <VerificationDocumentType, Uint8List>{};
    for (final entry in paths.entries) {
      prepared[entry.key] = await _imagePreparer.prepare(entry.value);
    }

    onStage?.call(VerificationUploadStage.uploading);
    try {
      return await _remoteDataSource.uploadDocuments(
        prepared,
        onSendProgress: onProgress == null
            ? null
            : (sent, total) {
                if (total > 0) onProgress((sent / total).clamp(0.0, 1.0));
              },
      );
    } catch (error) {
      throw VerificationRemoteDataSource.mapException(error);
    }
  }

  @override
  Future<VerificationDocumentsStatus> getDocuments() async {
    try {
      return await _remoteDataSource.getDocuments();
    } catch (error) {
      throw VerificationRemoteDataSource.mapException(error);
    }
  }

  @override
  Future<VerificationStatusResult> submitVerification(
    VerificationSubmission submission,
  ) async {
    try {
      return await _remoteDataSource.submitVerification(submission);
    } catch (error) {
      throw VerificationRemoteDataSource.mapException(error);
    }
  }

  @override
  Future<VerificationStatusResult> getVerificationStatus() async {
    try {
      return await _remoteDataSource.getVerificationStatus();
    } catch (error) {
      throw VerificationRemoteDataSource.mapException(error);
    }
  }
}
