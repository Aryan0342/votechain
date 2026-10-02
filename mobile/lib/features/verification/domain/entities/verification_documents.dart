/// Document kinds accepted by `POST /api/v1/verification/documents`.
enum VerificationDocumentType {
  cnicFront('cnicFront'),
  cnicBack('cnicBack'),
  selfie('selfie');

  const VerificationDocumentType(this.fieldName);

  /// Multipart field name / response key.
  final String fieldName;
}

/// Local image files to upload (any subset).
class VerificationDocumentFiles {
  const VerificationDocumentFiles({
    this.cnicFrontPath,
    this.cnicBackPath,
    this.selfiePath,
  });

  final String? cnicFrontPath;
  final String? cnicBackPath;
  final String? selfiePath;

  Map<VerificationDocumentType, String> get asMap => {
        if (cnicFrontPath != null)
          VerificationDocumentType.cnicFront: cnicFrontPath!,
        if (cnicBackPath != null)
          VerificationDocumentType.cnicBack: cnicBackPath!,
        if (selfiePath != null) VerificationDocumentType.selfie: selfiePath!,
      };
}

/// Metadata of one stored document on the backend.
class VerificationDocumentInfo {
  const VerificationDocumentInfo({required this.size, this.uploadedAt});

  final int size;
  final DateTime? uploadedAt;

  static VerificationDocumentInfo? tryParse(Object? json) {
    if (json is! Map) return null;
    final size = json['size'];
    final uploadedAt = json['uploadedAt'];
    return VerificationDocumentInfo(
      size: size is num ? size.toInt() : 0,
      uploadedAt:
          uploadedAt == null ? null : DateTime.tryParse(uploadedAt.toString()),
    );
  }
}

/// Which verification documents the backend currently holds.
class VerificationDocumentsStatus {
  const VerificationDocumentsStatus({
    this.cnicFront,
    this.cnicBack,
    this.selfie,
  });

  final VerificationDocumentInfo? cnicFront;
  final VerificationDocumentInfo? cnicBack;
  final VerificationDocumentInfo? selfie;

  bool get hasCnicImages => cnicFront != null && cnicBack != null;
  bool get isComplete => hasCnicImages && selfie != null;

  factory VerificationDocumentsStatus.fromJson(Map<String, dynamic> json) {
    return VerificationDocumentsStatus(
      cnicFront: VerificationDocumentInfo.tryParse(
        json[VerificationDocumentType.cnicFront.fieldName],
      ),
      cnicBack: VerificationDocumentInfo.tryParse(
        json[VerificationDocumentType.cnicBack.fieldName],
      ),
      selfie: VerificationDocumentInfo.tryParse(
        json[VerificationDocumentType.selfie.fieldName],
      ),
    );
  }
}

/// Upload pipeline stage, reported while uploading documents.
enum VerificationUploadStage {
  idle,
  preparing,
  uploading,
  uploaded,
  failed,
}
