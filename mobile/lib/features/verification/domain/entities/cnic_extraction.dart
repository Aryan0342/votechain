/// OCR-extracted CNIC identity fields.
class CnicExtraction {
  const CnicExtraction({
    required this.fullName,
    required this.fatherName,
    required this.cnicNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.nationality,
    required this.issueDate,
    required this.expiryDate,
    required this.ocrConfidence,
    this.uncertainFields = const {},
  });

  /// Names of the fields read from the card, as used in [uncertainFields].
  static const List<String> fieldKeys = [
    'fullName',
    'fatherName',
    'cnicNumber',
    'dateOfBirth',
    'gender',
    'issueDate',
    'expiryDate',
  ];

  static final RegExp _dashedCnicPattern = RegExp(r'^\d{5}-\d{7}-\d$');

  final String fullName;
  final String fatherName;
  final String cnicNumber;
  final String dateOfBirth;
  final String gender;
  final String nationality;
  final String issueDate;
  final String expiryDate;
  final double ocrConfidence;

  /// Fields the scan is not sure about: the voter is asked to check them.
  final Set<String> uncertainFields;

  /// Normalizes digit CNIC values to `XXXXX-XXXXXXX-X`.
  static String normalizeCnic(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 13) {
      return value.trim();
    }

    return '${digits.substring(0, 5)}-'
        '${digits.substring(5, 12)}-'
        '${digits.substring(12)}';
  }

  /// Returns true when [value] is a valid Pakistani CNIC number.
  static bool isValidCnic(String value) {
    return _dashedCnicPattern.hasMatch(normalizeCnic(value));
  }

  /// Copy with [cnicNumber] normalized to dashed format when possible.
  CnicExtraction withNormalizedCnic() {
    return copyWith(cnicNumber: normalizeCnic(cnicNumber));
  }

  /// The voter has checked or typed [field].
  CnicExtraction confirmed(String field) =>
      copyWith(uncertainFields: {...uncertainFields}..remove(field));

  CnicExtraction copyWith({
    String? fullName,
    String? fatherName,
    String? cnicNumber,
    String? dateOfBirth,
    String? gender,
    String? nationality,
    String? issueDate,
    String? expiryDate,
    double? ocrConfidence,
    Set<String>? uncertainFields,
  }) {
    return CnicExtraction(
      fullName: fullName ?? this.fullName,
      fatherName: fatherName ?? this.fatherName,
      cnicNumber: cnicNumber ?? this.cnicNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
      uncertainFields: uncertainFields ?? this.uncertainFields,
    );
  }
}
