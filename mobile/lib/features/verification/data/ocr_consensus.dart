import '../domain/entities/cnic_extraction.dart';
import 'cnic_parser.dart';

/// Combines several readings of the same card into one.
///
/// Each field takes the value most readings agree on (the earlier reading wins
/// a tie). A field is listed in [CnicExtraction.uncertainFields], so the voter
/// is asked to check it, when the readings do not agree, nothing was read, or
/// the value contradicts another field.
CnicExtraction combineReadings(List<CnicExtraction> readings) {
  final uncertain = <String>{};

  String vote(String field, String Function(CnicExtraction) valueOf) {
    final values = readings.map(valueOf).where((v) => v.isNotEmpty).toList();
    if (values.isEmpty) {
      uncertain.add(field);
      return '';
    }
    final counts = <String, int>{};
    for (final value in values) {
      counts.update(_key(value), (n) => n + 1, ifAbsent: () => 1);
    }
    var best = values.first;
    for (final value in values) {
      if (counts[_key(value)]! > counts[_key(best)]!) best = value;
    }
    if (readings.length > 1 && counts[_key(best)]! < 2) uncertain.add(field);
    return best;
  }

  final fullName = vote('fullName', (r) => r.fullName);
  final fatherName = vote('fatherName', (r) => r.fatherName);
  final cnic = vote('cnicNumber', (r) => r.cnicNumber);
  final dob = vote('dateOfBirth', (r) => r.dateOfBirth);
  final issue = vote('issueDate', (r) => r.issueDate);
  final expiry = vote('expiryDate', (r) => r.expiryDate);
  var gender = vote('gender', (r) => r.gender);

  // The last digit of a CNIC is odd for men and even for women. The single
  // letter M / F is easily missed by the recognizer, so suggest it from the
  // number, marked for checking; a contradiction means one of them is misread.
  if (CnicExtraction.isValidCnic(cnic)) {
    final implied = int.parse(cnic[cnic.length - 1]).isOdd ? 'Male' : 'Female';
    if (gender.isEmpty) {
      gender = implied;
    } else if ((gender == 'Male' || gender == 'Female') && gender != implied) {
      uncertain.addAll(['gender', 'cnicNumber']);
    }
  }

  if (!CnicParser.datesPlausible(dob: dob, issue: issue, expiry: expiry)) {
    uncertain.addAll(['dateOfBirth', 'issueDate', 'expiryDate']);
  }

  return CnicExtraction(
    fullName: fullName,
    fatherName: fatherName,
    cnicNumber: cnic,
    dateOfBirth: dob,
    gender: gender,
    nationality: '',
    issueDate: issue,
    expiryDate: expiry,
    ocrConfidence: (CnicExtraction.fieldKeys.length - uncertain.length) /
        CnicExtraction.fieldKeys.length,
    uncertainFields: uncertain,
  );
}

String _key(String value) =>
    value.toUpperCase().replaceAll(RegExp(r'\s+'), ' ').trim();
