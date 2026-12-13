import 'package:image_picker/image_picker.dart';

import '../domain/entities/cnic_extraction.dart';
import '../domain/failures/verification_failure.dart';
import '../domain/ocr_result.dart';
import '../domain/repositories/ocr_repository.dart';
import 'cnic_parser.dart';
import 'mlkit_ocr_service.dart';
import 'ocr_result_mapper.dart';

/// On-device CNIC OCR using Google ML Kit and deterministic parsing.
class LocalOcrRepositoryImpl implements OcrRepository {
  LocalOcrRepositoryImpl({
    MlKitOcrService? ocrService,
    CnicParser? parser,
    OcrResultMapper? mapper,
  })  : _ocrService = ocrService ?? const MlKitOcrService(),
        _parser = parser ?? const CnicParser(),
        _mapper = mapper ?? const OcrResultMapper();

  static const String notCnicMessage =
      'This does not look like a CNIC. Place the front of your CNIC flat in good light and take a clear photo.';

  static final RegExp _cnicPattern = RegExp(r'^[1-8]\d{4}-\d{7}-\d$');

  static const String ocrReadFailureMessage =
      'Unable to read the CNIC. Please upload a clearer image.';

  final MlKitOcrService _ocrService;
  final CnicParser _parser;
  final OcrResultMapper _mapper;

  @override
  Future<CnicExtraction> extractFromImage(XFile image) async {
    try {
      final document = await _ocrService
          .recognize(image)
          .timeout(const Duration(seconds: 40));
      if (document.normalizedLines.isEmpty && document.rawLines.isEmpty) {
        throw const VerificationFailure(ocrReadFailureMessage);
      }

      final OcrResult ocrResult = _parser.parseDocument(document);
      final extraction = _mapper.toCnicExtraction(ocrResult);

      final hasAnyField = extraction.fullName.isNotEmpty ||
          extraction.cnicNumber.isNotEmpty ||
          extraction.dateOfBirth.isNotEmpty ||
          extraction.gender.isNotEmpty ||
          extraction.fatherName.isNotEmpty ||
          extraction.issueDate.isNotEmpty ||
          extraction.expiryDate.isNotEmpty;

      // A blurry photo or something that is not a CNIC yields scraps: with no
      // CNIC number, at least two fields must have been read.
      final fieldCount = [
        extraction.fullName,
        extraction.fatherName,
        extraction.dateOfBirth,
        extraction.gender,
        extraction.issueDate,
        extraction.expiryDate,
      ].where((value) => value.isNotEmpty).length;

      if (!hasAnyField) {
        throw const VerificationFailure(ocrReadFailureMessage);
      }

      // Any other page (a book, a bill, a plain card) must not get through: a
      // real CNIC always shows a valid 13-digit number, and at least two more
      // fields (name, dates, gender) must have been read next to it.
      if (!_cnicPattern.hasMatch(extraction.cnicNumber) || fieldCount < 2) {
        throw const VerificationFailure(notCnicMessage);
      }

      return extraction;
    } on VerificationFailure {
      rethrow;
    } catch (_) {
      throw const VerificationFailure(ocrReadFailureMessage);
    }
  }
}
