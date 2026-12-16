import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:votechain_mobile/features/verification/data/local_ocr_repository_impl.dart';
import 'package:votechain_mobile/features/verification/data/mlkit_ocr_service.dart';
import 'package:votechain_mobile/features/verification/data/recognized_ocr_document.dart';
import 'package:votechain_mobile/features/verification/domain/failures/verification_failure.dart';

class _FakeOcr extends MlKitOcrService {
  const _FakeOcr(this.lines);

  final List<String> lines;

  @override
  Future<List<RecognizedOcrDocument>> recognizePasses(XFile image) async => [
        RecognizedOcrDocument(
          rawLines: lines,
          normalizedLines: lines,
          blocks: const [],
          rawText: lines.join('\n'),
          normalizedText: lines.join('\n'),
        ),
      ];
}

LocalOcrRepositoryImpl _repo(List<String> lines, {bool portrait = true}) =>
    LocalOcrRepositoryImpl(
      ocrService: _FakeOcr(lines),
      hasPortrait: (_) async => portrait,
    );

void main() {
  final image = XFile('unused.jpg');

  test('a real CNIC is accepted', () async {
    final result = await _repo([
      'ISLAMIC REPUBLIC OF PAKISTAN',
      'NATIONAL IDENTITY CARD',
      'Name',
      'Ali Raza',
      'Father Name',
      'Muhammad Raza',
      'Gender',
      'Male',
      'Identity Number',
      '35201-1234567-1',
      'Date of Birth',
      '12.03.1998',
    ]).extractFromImage(image);
    expect(result.cnicNumber, '35201-1234567-1');
    expect(result.fullName, isNotEmpty);
  });

  test('an ordinary page with names and dates but no CNIC number is refused',
      () async {
    expect(
      _repo([
        'Name',
        'Chapter 4: Distributed Systems',
        'Father Name',
        'Date of Birth',
        '12.03.1998',
        'Gender',
        'Male',
        'Date of Issue',
        '01.01.2020',
      ]).extractFromImage(image),
      throwsA(isA<VerificationFailure>().having(
        (e) => e.message,
        'message',
        LocalOcrRepositoryImpl.notCnicMessage,
      )),
    );
  });

  test('a CNIC number alone, with nothing else read, is refused', () async {
    expect(
      _repo(['Identity Number', '35201-1234567-1']).extractFromImage(image),
      throwsA(isA<VerificationFailure>()),
    );
  });

  test('an unreadable image is refused', () async {
    expect(
      _repo(const []).extractFromImage(image),
      throwsA(isA<VerificationFailure>()),
    );
  });

  test('correct text but no portrait photo is refused', () async {
    expect(
      _repo([
        'Name',
        'Ali Raza',
        'Father Name',
        'Muhammad Raza',
        'Gender',
        'Male',
        'Identity Number',
        '35201-1234567-1',
        'Date of Birth',
        '12.03.1998',
      ], portrait: false)
          .extractFromImage(image),
      throwsA(isA<VerificationFailure>().having(
        (e) => e.message,
        'message',
        LocalOcrRepositoryImpl.noPortraitMessage,
      )),
    );
  });
}
