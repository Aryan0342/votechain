import 'dart:io';
import 'dart:math' as math;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'cnic_image_preprocessor.dart';
import 'ocr_debug_logger.dart';
import 'ocr_layout.dart';
import 'recognized_ocr_document.dart';

/// Runs on-device text recognition using Google ML Kit.
class MlKitOcrService {
  const MlKitOcrService({
    CnicImagePreprocessor? preprocessor,
  }) : _preprocessor = preprocessor ?? const CnicImagePreprocessor();

  final CnicImagePreprocessor _preprocessor;

  /// Reads the card three times: the upright photo, the untouched photo and a
  /// high-contrast version. A letter misread once is rarely misread the same
  /// way in another version, so comparing them exposes mistakes.
  Future<List<RecognizedOcrDocument>> recognizePasses(XFile image) async {
    final prepared = await _preprocessor.preprocess(image);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final documents = <RecognizedOcrDocument>[];
      for (final path in [
        prepared.cleanFile.path,
        image.path,
        prepared.file.path,
      ]) {
        final recognized =
            await recognizer.processImage(InputImage.fromFilePath(path));
        final document = _toDocument(recognized);
        OcrDebugLogger.logDocument(document);
        documents.add(document);
      }
      return documents;
    } finally {
      await recognizer.close();
      // Copies of an identity card must not stay behind in the temp folder.
      for (final copy in [prepared.cleanFile, prepared.file]) {
        try {
          await File(copy.path).delete();
        } catch (_) {}
      }
    }
  }

  RecognizedOcrDocument _toDocument(RecognizedText recognized) {
    final lines = layoutOcrLines([
      for (final block in recognized.blocks)
        for (final line in block.lines)
          [
            for (final element in line.elements)
              OcrRawWord(element.text, [
                for (final p in element.cornerPoints)
                  math.Point(p.x.toDouble(), p.y.toDouble()),
              ]),
          ],
    ]);
    final texts = List<String>.unmodifiable(lines.map((line) => line.text));
    return RecognizedOcrDocument(
      rawLines: texts,
      normalizedLines: texts,
      blocks: [
        for (final line in lines) OcrTextBlock(text: line.text, lines: [line]),
      ],
      orderedLines: lines,
      rawText: texts.join('\n'),
      normalizedText: texts.join('\n'),
    );
  }
}
