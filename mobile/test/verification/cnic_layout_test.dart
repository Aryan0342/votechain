import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/verification/data/cnic_parser.dart';
import 'package:votechain_mobile/features/verification/data/ocr_consensus.dart';
import 'package:votechain_mobile/features/verification/data/ocr_layout.dart';
import 'package:votechain_mobile/features/verification/data/recognized_ocr_document.dart';
import 'package:votechain_mobile/features/verification/data/verification_progress_storage.dart';
import 'package:votechain_mobile/features/verification/domain/entities/cnic_extraction.dart';
import 'package:votechain_mobile/features/verification/domain/ocr_result.dart';

/// One printed word: text, left, top, height. Its width follows its length.
typedef _W = (String, double, double, double);

/// The front of a Smart CNIC: two columns, and the Urdu names read as scraps
/// on the right of the English ones.
List<List<_W>> _card({
  String dob = '01.02.2003',
  String cnic = '35202-1234567-1',
}) =>
    [
      [('PAKISTAN', 300, 20, 40), ('National', 520, 25, 26)],
      [('Name', 300, 100, 18), ('pU', 700, 98, 22)],
      [
        ('Muhammad', 300, 124, 26),
        ('Ali', 412, 124, 26),
        ('Uls', 700, 120, 34)
      ],
      [('Father', 300, 180, 18), ('Name', 360, 180, 18)],
      [('Nasir', 300, 204, 26), ('Khan', 374, 204, 26), ('Jsle', 690, 200, 34)],
      [
        ('Gender', 300, 260, 18),
        ('Country', 480, 260, 18),
        ('of', 549, 260, 18),
        ('Stay', 573, 260, 18),
      ],
      [('M', 300, 284, 26), ('Pakistan', 480, 284, 26)],
      [
        ('Identity', 300, 340, 18),
        ('Number', 378, 340, 18),
        ('Date', 620, 340, 18),
        ('of', 662, 340, 18),
        ('Birth', 686, 340, 18),
      ],
      [(cnic, 300, 364, 26), (dob, 620, 364, 26)],
      [
        ('Date', 300, 420, 18),
        ('of', 342, 420, 18),
        ('Issue', 366, 420, 18),
        ('Date', 620, 420, 18),
        ('of', 662, 420, 18),
        ('Expiry', 686, 420, 18),
      ],
      [('05.06.2021', 300, 444, 26), ('05.06.2031', 620, 444, 26)],
    ];

OcrResult _read(List<List<_W>> rows, {double degrees = 0}) {
  final a = degrees * math.pi / 180;
  math.Point<double> turn(double x, double y) => math.Point(
        x * math.cos(a) - y * math.sin(a),
        x * math.sin(a) + y * math.cos(a),
      );
  OcrRawWord word(_W w) {
    final (text, x, y, h) = w;
    final right = x + text.length * h * 0.5;
    return OcrRawWord(text, [
      turn(x, y),
      turn(right, y),
      turn(right, y + h),
      turn(x, y + h),
    ]);
  }

  final lines = layoutOcrLines([
    for (final row in rows) [for (final w in row) word(w)],
  ]);
  final texts = lines.map((l) => l.text).toList();
  return const CnicParser().parseDocument(
    RecognizedOcrDocument(
      rawLines: texts,
      normalizedLines: texts,
      blocks: const [],
      orderedLines: lines,
      rawText: '',
      normalizedText: '',
    ),
  );
}

CnicExtraction _reading({
  String name = 'Ali Raza',
  String cnic = '35202-1234567-1',
  String gender = 'Male',
}) =>
    CnicExtraction(
      fullName: name,
      fatherName: 'Nasir Khan',
      cnicNumber: cnic,
      dateOfBirth: '01.02.2000',
      gender: gender,
      nationality: '',
      issueDate: '05.06.2021',
      expiryDate: '05.06.2031',
      ocrConfidence: 1,
    );

void main() {
  const parser = CnicParser();

  for (final degrees in [0.0, 6.0, -8.0, 90.0, 180.0]) {
    test('reads every field exactly, card turned $degrees degrees', () {
      final result = _read(_card(), degrees: degrees);
      expect(result.name, 'Muhammad Ali');
      expect(result.fatherName, 'Nasir Khan');
      expect(result.cnic, '35202-1234567-1');
      expect(result.gender, 'Male');
      expect(result.dateOfBirth, '01.02.2003');
      expect(result.issueDate, '05.06.2021');
      expect(result.expiryDate, '05.06.2031');
    });
  }

  test('an unreadable birth date is left empty, not filled with another', () {
    final result = _read(_card(dob: '0102.2003'));
    expect(result.dateOfBirth, isNull);
    expect(result.issueDate, '05.06.2021');
    expect(result.expiryDate, '05.06.2031');
  });

  test('an unreadable CNIC number is never made up from the dates', () {
    expect(_read(_card(cnic: '35202-12#4567')).cnic, isNull);
    expect(
      parser.parse([
        'Date of Birth',
        '12.03.1998',
        'Date of Issue',
        '01.01.2020',
      ]).cnic,
      isNull,
    );
  });

  test('a long name on two lines, and short names, keep their spaces', () {
    final rows = _card()
      ..[2] = [('Muhammad', 300, 124, 26)]
      ..insert(3, [('Ali', 300, 152, 26)]);
    expect(_read(rows).name, 'Muhammad Ali');
    expect(parser.parse(['Name', 'Ali', 'Khan']).name, 'Ali Khan');
  });

  test('a missed name is left empty instead of taking the next text', () {
    final result = _read(_card()..[2] = [('Uls', 700, 120, 34)]);
    expect(result.name, isNull);
    expect(result.fatherName, 'Nasir Khan');
  });

  test('particles, hyphens and misread letters in names', () {
    expect(parser.parse(['Name', 'Habib ur Rehman']).name, 'Habib ur Rehman');
    expect(parser.parse(['Name', 'Zia-ud-Din']).name, 'Zia-ud-Din');
    expect(parser.parse(['Name', 'A1i Raza']).name, 'Ali Raza');
  });

  test('an impossible date is not accepted', () {
    expect(
      parser.parse(['Date of Birth', '31.02.1998']).dateOfBirth,
      isNull,
    );
  });

  group('combining readings', () {
    test('the majority wins and is certain', () {
      final result = combineReadings([
        _reading(name: 'Ali Roza'),
        _reading(),
        _reading(),
      ]);
      expect(result.fullName, 'Ali Raza');
      expect(result.uncertainFields, isEmpty);
      expect(result.ocrConfidence, 1);
    });

    test('readings that disagree are marked for checking', () {
      final result = combineReadings([_reading(), _reading(name: 'Ali Roza')]);
      expect(result.uncertainFields, {'fullName'});
      expect(result.confirmed('fullName').uncertainFields, isEmpty);
    });

    test('a missed gender is suggested from the number, marked', () {
      final result = combineReadings(
        [_reading(gender: ''), _reading(gender: '')],
      );
      expect(result.gender, 'Male');
      expect(result.uncertainFields, {'gender'});
    });

    test('a number that contradicts the gender is marked', () {
      final misread = _reading(cnic: '35202-1234567-2');
      expect(
        combineReadings([misread, misread]).uncertainFields,
        {'gender', 'cnicNumber'},
      );
    });

    test('the marks survive an app restart', () {
      final result = combineReadings([_reading(), _reading(name: 'Ali Roza')]);
      final restored =
          CnicExtractionCodec.tryDecode(CnicExtractionCodec.encode(result));
      expect(restored!.uncertainFields, {'fullName'});
    });
  });
}
