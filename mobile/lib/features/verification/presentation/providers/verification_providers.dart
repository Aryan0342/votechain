import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/verification_remote_data_source.dart';
import '../../data/verification_repository_impl.dart';
import '../../domain/entities/cnic_extraction.dart';
import '../../domain/entities/verification_documents.dart';
import '../../domain/entities/verification_status_result.dart';
import '../../domain/entities/verification_phase.dart';
import '../../domain/failures/verification_failure.dart';
import '../../domain/repositories/verification_repository.dart';
import '../../data/local_ocr_repository_impl.dart';
import '../../data/verification_progress_storage.dart';
import '../../domain/entities/verification_local_step.dart';
import '../controllers/ocr_controller.dart';
import 'ocr_providers.dart';

final verificationProgressStorageProvider =
    Provider<VerificationProgressStorage>((_) => VerificationProgressStorage());

final verificationRemoteDataSourceProvider =
    Provider<VerificationRemoteDataSource>((ref) {
  return VerificationRemoteDataSource(ref.watch(dioProvider));
});

final verificationRepositoryProvider = Provider<VerificationRepository>(
  (ref) => VerificationRepositoryImpl(
    remoteDataSource: ref.watch(verificationRemoteDataSourceProvider),
  ),
);

/// Shared verification flow state across upload → pending screens.
class VerificationFlowState {
  const VerificationFlowState({
    this.frontUploaded = false,
    this.backUploaded = false,
    this.cnicFrontImagePath,
    this.cnicBackImagePath,
    this.isScanning = false,
    this.activeScanStep = ScanPipelineStep.uploadComplete,
    this.extraction,
    this.manuallyEditedFields = const {},
    this.isSubmitting = false,
    this.errorMessage,
    this.uploadStage = VerificationUploadStage.idle,
    this.uploadProgress = 0,
    this.documentsUploaded = false,
    this.needsCnicRecapture = false,
    this.scanFailed = false,
  });

  final bool frontUploaded;
  final bool backUploaded;

  /// Local paths of the captured CNIC photos (uploaded before submit).
  final String? cnicFrontImagePath;
  final String? cnicBackImagePath;
  final bool isScanning;
  final ScanPipelineStep activeScanStep;
  final CnicExtraction? extraction;

  /// Field keys the user changed on review — never overwritten by later OCR.
  final Set<String> manuallyEditedFields;
  final bool isSubmitting;
  final String? errorMessage;

  /// Progress of the documents upload (CNIC front/back + selfie).
  final VerificationUploadStage uploadStage;
  final double uploadProgress;

  /// True once the backend holds the current CNIC photos and selfie.
  final bool documentsUploaded;

  /// A CNIC photo is missing locally and must be captured again.
  final bool needsCnicRecapture;

  /// The last scan could not read the CNIC.
  final bool scanFailed;

  bool get canContinueUpload => frontUploaded && backUploaded;

  bool get isUploadingDocuments =>
      uploadStage == VerificationUploadStage.preparing ||
      uploadStage == VerificationUploadStage.uploading;

  bool get canSubmitVerification =>
      extraction != null &&
      cnicFrontImagePath != null &&
      cnicBackImagePath != null;

  VerificationFlowState copyWith({
    bool? frontUploaded,
    bool? backUploaded,
    String? cnicFrontImagePath,
    String? cnicBackImagePath,
    bool? isScanning,
    ScanPipelineStep? activeScanStep,
    CnicExtraction? extraction,
    Set<String>? manuallyEditedFields,
    bool? isSubmitting,
    String? errorMessage,
    VerificationUploadStage? uploadStage,
    double? uploadProgress,
    bool? documentsUploaded,
    bool? needsCnicRecapture,
    bool? scanFailed,
    bool clearError = false,
    bool clearFrontImage = false,
    bool clearBackImage = false,
  }) {
    return VerificationFlowState(
      frontUploaded: frontUploaded ?? this.frontUploaded,
      backUploaded: backUploaded ?? this.backUploaded,
      cnicFrontImagePath: clearFrontImage
          ? null
          : cnicFrontImagePath ?? this.cnicFrontImagePath,
      cnicBackImagePath:
          clearBackImage ? null : cnicBackImagePath ?? this.cnicBackImagePath,
      isScanning: isScanning ?? this.isScanning,
      activeScanStep: activeScanStep ?? this.activeScanStep,
      extraction: extraction ?? this.extraction,
      manuallyEditedFields: manuallyEditedFields ?? this.manuallyEditedFields,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      uploadStage: uploadStage ?? this.uploadStage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      documentsUploaded: documentsUploaded ?? this.documentsUploaded,
      needsCnicRecapture: needsCnicRecapture ?? this.needsCnicRecapture,
      scanFailed: scanFailed ?? this.scanFailed,
    );
  }
}

class VerificationFlowController extends StateNotifier<VerificationFlowState> {
  VerificationFlowController(
    this._repository,
    this._ocrController,
    this._progressStorage, {
    Future<bool> Function(String path)? fileExists,
  })  : _fileExists = fileExists ?? ((path) => File(path).exists()),
        super(const VerificationFlowState());

  final VerificationRepository _repository;
  final OcrController _ocrController;
  final VerificationProgressStorage _progressStorage;
  final Future<bool> Function(String path) _fileExists;
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _frontImage;

  /// Authenticated user that owns locally persisted verification progress.
  String? _boundUserId;

  /// Binds progress persistence to [userId] for the active session.
  void bindUser(String userId) {
    _boundUserId = userId;
  }

  /// Clears in-memory verification UI state without requiring a prior bind.
  void resetSessionState() {
    _frontImage = null;
    state = const VerificationFlowState();
  }

  Future<void> pickFrontImage(ImageSource source) async {
    final image = await _imagePicker.pickImage(
      source: source,
      // Compression smears small print; the upload is compressed later.
      imageQuality: 100,
    );
    if (image == null) return;

    _frontImage = image;
    state = state.copyWith(
      frontUploaded: true,
      cnicFrontImagePath: image.path,
      // A new photo is read afresh; corrections belonged to the old one.
      manuallyEditedFields: const {},
      documentsUploaded: false,
      uploadStage: VerificationUploadStage.idle,
      needsCnicRecapture: false,
      clearError: true,
    );
    await _persistProgress(step: VerificationLocalStep.upload);
  }

  Future<void> pickBackImage(ImageSource source) async {
    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (image == null) return;

    state = state.copyWith(
      backUploaded: true,
      cnicBackImagePath: image.path,
      documentsUploaded: false,
      uploadStage: VerificationUploadStage.idle,
      needsCnicRecapture: false,
      clearError: true,
    );
    await _persistProgress(step: VerificationLocalStep.upload);
  }

  Future<void> restoreSavedProgress(VerificationSavedProgress? saved) async {
    if (saved == null) return;

    final frontPath = saved.cnicFrontImagePath;
    _frontImage =
        saved.frontUploaded && frontPath != null ? XFile(frontPath) : null;

    state = VerificationFlowState(
      frontUploaded: saved.frontUploaded,
      backUploaded: saved.backUploaded,
      cnicFrontImagePath: saved.cnicFrontImagePath,
      cnicBackImagePath: saved.cnicBackImagePath,
      extraction: saved.extraction,
      needsCnicRecapture: saved.missingImages,
      errorMessage: saved.missingImages ? _missingCnicPhotoMessage : null,
    );
  }

  static const _missingCnicPhotoMessage =
      'Your saved CNIC photo is no longer available on this device. '
      'Please capture the missing side again.';

  Future<void> clearSavedProgress() => _progressStorage.clear();

  Future<void> _persistProgress({
    required VerificationLocalStep step,
    CnicExtraction? extraction,
  }) async {
    final userId = _boundUserId;
    if (userId == null || userId.isEmpty) {
      return;
    }

    await _progressStorage.save(
      userId: userId,
      step: step,
      extraction: extraction ?? state.extraction,
      frontUploaded: state.frontUploaded,
      backUploaded: state.backUploaded,
      cnicFrontImagePath: state.cnicFrontImagePath,
      cnicBackImagePath: state.cnicBackImagePath,
    );
  }

  void resetUploads() {
    resetSessionState();
    unawaited(_progressStorage.clear());
  }

  Future<void> runScanPipeline() async {
    final frontImage = _frontImage;
    if (frontImage == null) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: 'CNIC front image is missing. Please upload again.',
      );
      return;
    }

    state = state.copyWith(
      isScanning: true,
      scanFailed: false,
      activeScanStep: ScanPipelineStep.uploadComplete,
      clearError: true,
    );

    state = state.copyWith(activeScanStep: ScanPipelineStep.detectingDocument);
    if (!mounted) return;

    state =
        state.copyWith(activeScanStep: ScanPipelineStep.extractingInformation);

    try {
      final extraction = await _ocrController.extractFromImage(frontImage);
      if (!mounted) return;

      final merged = _preserveManualEdits(
        ocrExtraction: extraction,
        previous: state.extraction,
        editedFields: state.manuallyEditedFields,
      );

      state = state.copyWith(
        isScanning: false,
        activeScanStep: ScanPipelineStep.faceVerification,
        extraction: merged,
      );
      await _persistProgress(
        step: VerificationLocalStep.ocrCompleted,
        extraction: merged,
      );
    } on VerificationFailure catch (error) {
      if (!mounted) return;
      state = state.copyWith(
        isScanning: false,
        scanFailed: true,
        errorMessage: error.message,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isScanning: false,
        scanFailed: true,
        errorMessage: LocalOcrRepositoryImpl.ocrReadFailureMessage,
      );
    }
  }

  /// Leaves a failed scan: the front photo is dropped so a new one is taken.
  void discardFrontPhoto() {
    _frontImage = null;
    state = state.copyWith(
      frontUploaded: false,
      clearFrontImage: true,
      scanFailed: false,
      clearError: true,
    );
    unawaited(_persistProgress(step: VerificationLocalStep.upload));
  }

  void updateExtraction(CnicExtraction extraction) {
    final previous = state.extraction;
    final normalized = extraction.withNormalizedCnic();
    final edited = Set<String>.from(state.manuallyEditedFields);
    if (previous != null) {
      if (previous.fullName != normalized.fullName) edited.add('fullName');
      if (previous.fatherName != normalized.fatherName) {
        edited.add('fatherName');
      }
      if (previous.cnicNumber != normalized.cnicNumber) {
        edited.add('cnicNumber');
      }
      if (previous.dateOfBirth != normalized.dateOfBirth) {
        edited.add('dateOfBirth');
      }
      if (previous.gender != normalized.gender) edited.add('gender');
      if (previous.issueDate != normalized.issueDate) edited.add('issueDate');
      if (previous.expiryDate != normalized.expiryDate) {
        edited.add('expiryDate');
      }
    }

    state = state.copyWith(
      extraction: normalized,
      manuallyEditedFields: edited,
      clearError: true,
    );
    unawaited(
      _persistProgress(
        step: VerificationLocalStep.ocrCompleted,
        extraction: normalized,
      ),
    );
  }

  /// Keeps user-edited review fields when OCR runs again.
  CnicExtraction _preserveManualEdits({
    required CnicExtraction ocrExtraction,
    required CnicExtraction? previous,
    required Set<String> editedFields,
  }) {
    if (previous == null || editedFields.isEmpty) return ocrExtraction;

    return ocrExtraction.copyWith(
      uncertainFields: ocrExtraction.uncertainFields.difference(editedFields),
      fullName: editedFields.contains('fullName')
          ? previous.fullName
          : ocrExtraction.fullName,
      fatherName: editedFields.contains('fatherName')
          ? previous.fatherName
          : ocrExtraction.fatherName,
      cnicNumber: editedFields.contains('cnicNumber')
          ? previous.cnicNumber
          : ocrExtraction.cnicNumber,
      dateOfBirth: editedFields.contains('dateOfBirth')
          ? previous.dateOfBirth
          : ocrExtraction.dateOfBirth,
      gender: editedFields.contains('gender')
          ? previous.gender
          : ocrExtraction.gender,
      issueDate: editedFields.contains('issueDate')
          ? previous.issueDate
          : ocrExtraction.issueDate,
      expiryDate: editedFields.contains('expiryDate')
          ? previous.expiryDate
          : ocrExtraction.expiryDate,
    );
  }

  Future<bool> submitForReview() async {
    final extraction = state.extraction;
    if (extraction == null) return false;

    final normalized = extraction.withNormalizedCnic();
    if (!CnicExtraction.isValidCnic(normalized.cnicNumber)) {
      state = state.copyWith(
        extraction: normalized,
        errorMessage:
            'Enter a valid CNIC in the format 35202-1234567-1 before continuing.',
      );
      return false;
    }

    state = state.copyWith(
      extraction: normalized,
      isSubmitting: true,
      clearError: true,
    );
    try {
      await _repository.submitForAdminReview(normalized);
      state = state.copyWith(isSubmitting: false);
      await _persistProgress(
        step: VerificationLocalStep.facePending,
        extraction: normalized,
      );
      return true;
    } on VerificationFailure catch (error) {
      // For example "CNIC is already registered to another account".
      state = state.copyWith(isSubmitting: false, errorMessage: error.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to continue verification. Please try again.',
      );
      return false;
    }
  }

  /// Marks missing CNIC photos so the user is sent back to recapture them.
  ///
  /// Returns true when both CNIC photos still exist on disk.
  Future<bool> _ensureCnicPhotosAvailable() async {
    final frontPath = state.cnicFrontImagePath;
    final backPath = state.cnicBackImagePath;
    final frontOk = frontPath != null && await _fileExists(frontPath);
    final backOk = backPath != null && await _fileExists(backPath);
    if (frontOk && backOk) return true;
    if (!mounted) return false;

    if (!frontOk) _frontImage = null;
    state = state.copyWith(
      frontUploaded: frontOk,
      backUploaded: backOk,
      clearFrontImage: !frontOk,
      clearBackImage: !backOk,
      documentsUploaded: false,
      needsCnicRecapture: true,
      uploadStage: VerificationUploadStage.failed,
      isSubmitting: false,
      errorMessage: _missingCnicPhotoMessage,
    );
    await _persistProgress(step: VerificationLocalStep.upload);
    return false;
  }

  /// Forgets a previous upload (e.g. after a new selfie was captured).
  void resetDocumentUpload() {
    state = state.copyWith(
      uploadStage: VerificationUploadStage.idle,
      uploadProgress: 0,
      documentsUploaded: false,
      needsCnicRecapture: false,
      clearError: true,
    );
  }

  /// Compresses and uploads CNIC front/back and the liveness [selfiePath].
  Future<bool> uploadDocuments({required String selfiePath}) async {
    if (state.isUploadingDocuments) return false;

    state = state.copyWith(
      uploadStage: VerificationUploadStage.preparing,
      uploadProgress: 0,
      documentsUploaded: false,
      needsCnicRecapture: false,
      clearError: true,
    );

    if (!await _ensureCnicPhotosAvailable()) return false;

    try {
      final documents = await _repository.uploadDocuments(
        VerificationDocumentFiles(
          cnicFrontPath: state.cnicFrontImagePath,
          cnicBackPath: state.cnicBackImagePath,
          selfiePath: selfiePath,
        ),
        onStage: (stage) {
          if (mounted) state = state.copyWith(uploadStage: stage);
        },
        onProgress: (progress) {
          if (mounted) state = state.copyWith(uploadProgress: progress);
        },
      );
      if (!mounted) return false;

      if (!documents.isComplete) {
        state = state.copyWith(
          uploadStage: VerificationUploadStage.failed,
          errorMessage:
              'The server did not confirm all documents. Please try again.',
        );
        return false;
      }

      state = state.copyWith(
        uploadStage: VerificationUploadStage.uploaded,
        uploadProgress: 1,
        documentsUploaded: true,
      );
      return true;
    } on VerificationFailure catch (error) {
      if (!mounted) return false;
      state = state.copyWith(
        uploadStage: VerificationUploadStage.failed,
        errorMessage: error.message,
      );
      return false;
    } catch (_) {
      if (!mounted) return false;
      state = state.copyWith(
        uploadStage: VerificationUploadStage.failed,
        errorMessage: 'Unable to upload your documents. Please try again.',
      );
      return false;
    }
  }

  /// Submits the completed verification package to the backend.
  ///
  /// Uploads the CNIC photos and [selfiePath] first if they are not already
  /// on the server, then submits `{ cnicNumber }`.
  Future<VerificationStatusResult?> submitVerification({
    String? selfiePath,
  }) async {
    final extraction = state.extraction;
    if (extraction == null) {
      state = state.copyWith(
        errorMessage:
            'Verification data is incomplete. Please restart the flow.',
      );
      return null;
    }

    final normalized = extraction.withNormalizedCnic();
    if (!CnicExtraction.isValidCnic(normalized.cnicNumber)) {
      state = state.copyWith(
        extraction: normalized,
        errorMessage: 'CNIC is missing or invalid. Go back and enter your CNIC '
            '(35202-1234567-1) on the review screen.',
      );
      return null;
    }

    state = state.copyWith(
      extraction: normalized,
      isSubmitting: true,
      needsCnicRecapture: false,
      clearError: true,
    );

    if (!state.documentsUploaded) {
      if (selfiePath == null) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage:
              'Your selfie is missing. Please repeat the face liveness check.',
        );
        return null;
      }
      final uploaded = await uploadDocuments(selfiePath: selfiePath);
      if (!mounted) return null;
      if (!uploaded) {
        state = state.copyWith(isSubmitting: false);
        return null;
      }
      state = state.copyWith(isSubmitting: true);
    }

    try {
      final status = await _repository.submitVerification(
        VerificationSubmission(cnicNumber: normalized.cnicNumber),
      );
      if (!mounted) return status;
      state = state.copyWith(isSubmitting: false);
      await _progressStorage.clear();
      return status;
    } on VerificationFailure catch (error) {
      if (!mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        // The server may reject missing documents (422) — re-upload on retry.
        documentsUploaded: false,
        errorMessage: error.message,
      );
      return null;
    } catch (_) {
      if (!mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        documentsUploaded: false,
        errorMessage: 'Unable to submit verification. Please try again.',
      );
      return null;
    }
  }
}

final verificationFlowControllerProvider =
    StateNotifierProvider<VerificationFlowController, VerificationFlowState>(
  (ref) => VerificationFlowController(
    ref.watch(verificationRepositoryProvider),
    ref.watch(ocrControllerProvider),
    ref.watch(verificationProgressStorageProvider),
  ),
);
