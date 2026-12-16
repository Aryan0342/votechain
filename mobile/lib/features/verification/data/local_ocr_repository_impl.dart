import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/entities/cnic_extraction.dart';
import '../domain/failures/verification_failure.dart';
import '../domain/repositories/ocr_repository.dart';
import 'cnic_parser.dart';
import 'mlkit_ocr_service.dart';
import 'ocr_consensus.dart';
import 'ocr_result_mapper.dart';

/// On-device CNIC OCR using Google ML Kit and deterministic parsing.
class LocalOcrRepositoryImpl implements OcrRepository {
  LocalOcrRepositoryImpl({
    MlKitOcrService? ocrService,
    CnicParser? parser,
    OcrResultMapper? mapper,
    Future<bool> Function(XFile image)? hasPortrait,
  })  : _hasPortrait = hasPortrait ?? _detectPortrait,
        _ocrService = ocrService ?? const MlKitOcrService(),
        _parser = parser ?? const CnicParser(),
        _mapper = mapper ?? const OcrResultMapper();

  static const String notCnicMessage =
      'This does not look like a CNIC. Place the front of your CNIC flat in good light and take a clear photo.';

  static final RegExp _cnicPattern = RegExp(r'^[1-8]\d{4}-\d{7}-\d$');

  static const String noPortraitMessage =
      'We could not see the portrait photo on this card. Take a clear photo of the front of your CNIC with your picture visible.';

  /// A real CNIC carries the holder's portrait; a printed page of text does not.
  /// If the detector itself fails the check is skipped rather than blocking a
  /// genuine card.
  static Future<bool> _detectPortrait(XFile image) async {
    final detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.03,
      ),
    );
    try {
      final faces =
          await detector.processImage(InputImage.fromFilePath(image.path));
      return faces.isNotEmpty;
    } catch (_) {
      return true;
    } finally {
      await detector.close();
    }
  }

  static const String ocrReadFailureMessage =
      'Unable to read the CNIC. Please upload a clearer image.';

  final Future<bool> Function(XFile image) _hasPortrait;
  final MlKitOcrService _ocrService;
  final CnicParser _parser;
  final OcrResultMapper _mapper;

  @override
  Future<CnicExtraction> extractFromImage(XFile image) async {
    try {
      final documents = await _ocrService
          .recognizePasses(image)
          .timeout(const Duration(seconds: 40));
      final readings = [
        for (final document in documents)
          if (document.rawLines.isNotEmpty)
            _mapper.toCnicExtraction(_parser.parseDocument(document)),
      ];
      if (readings.isEmpty) {
        throw const VerificationFailure(ocrReadFailureMessage);
      }
      final extraction = combineReadings(readings);

      // Gender counts only when it was read, not when the number suggested it.
      final fieldCount = [
        extraction.fullName,
        extraction.fatherName,
        extraction.dateOfBirth,
        if (readings.any((r) => r.gender.isNotEmpty)) extraction.gender,
        extraction.issueDate,
        extraction.expiryDate,
      ].where((value) => value.isNotEmpty).length;
      final hasAnyField = fieldCount > 0 || extraction.cnicNumber.isNotEmpty;

      if (!hasAnyField) {
        throw const VerificationFailure(ocrReadFailureMessage);
      }

      // Any other page (a book, a bill, a plain card) must not get through: a
      // real CNIC always shows a valid 13-digit number, and at least two more
      // fields (name, dates, gender) must have been read next to it.
      if (!_cnicPattern.hasMatch(extraction.cnicNumber) || fieldCount < 2) {
        throw const VerificationFailure(notCnicMessage);
      }

      if (!await _hasPortrait(image)) {
        throw const VerificationFailure(noPortraitMessage);
      }

      return extraction;
    } on VerificationFailure {
      rethrow;
    } catch (_) {
      throw const VerificationFailure(ocrReadFailureMessage);
    }
  }
}
