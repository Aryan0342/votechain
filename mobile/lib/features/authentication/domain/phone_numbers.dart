/// A country a voter can pick for the phone number.
class PhoneCountry {
  const PhoneCountry({
    required this.iso,
    required this.dialCode,
    required this.nameEn,
    required this.nameUr,
    required this.minDigits,
    required this.maxDigits,
  });

  /// Two-letter country code, also used to draw the flag.
  final String iso;

  /// Digits after the plus sign, e.g. `92`.
  final String dialCode;
  final String nameEn;
  final String nameUr;

  /// Length of the number without the country code and without a leading 0.
  final int minDigits;
  final int maxDigits;

  String get plusCode => '+$dialCode';

  /// The flag as an emoji (two regional-indicator letters).
  String get flag => String.fromCharCodes(
        iso.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
      );
}

/// Why a phone number was rejected.
enum PhoneIssue { empty, tooShort, tooLong, pakistanFormat }

/// Countries, phone number checks and formatting.
abstract final class PhoneNumbers {
  static const pakistan = PhoneCountry(
    iso: 'PK',
    dialCode: '92',
    nameEn: 'Pakistan',
    nameUr: 'پاکستان',
    minDigits: 10,
    maxDigits: 10,
  );

  /// Pakistan first (the default), then the others people are most likely to use.
  static const countries = <PhoneCountry>[
    pakistan,
    PhoneCountry(
        iso: 'AE',
        dialCode: '971',
        nameEn: 'United Arab Emirates',
        nameUr: 'متحدہ عرب امارات',
        minDigits: 9,
        maxDigits: 9),
    PhoneCountry(
        iso: 'SA',
        dialCode: '966',
        nameEn: 'Saudi Arabia',
        nameUr: 'سعودی عرب',
        minDigits: 9,
        maxDigits: 9),
    PhoneCountry(
        iso: 'GB',
        dialCode: '44',
        nameEn: 'United Kingdom',
        nameUr: 'برطانیہ',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'US',
        dialCode: '1',
        nameEn: 'United States / Canada',
        nameUr: 'امریکا / کینیڈا',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'IN',
        dialCode: '91',
        nameEn: 'India',
        nameUr: 'بھارت',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'BD',
        dialCode: '880',
        nameEn: 'Bangladesh',
        nameUr: 'بنگلہ دیش',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'AF',
        dialCode: '93',
        nameEn: 'Afghanistan',
        nameUr: 'افغانستان',
        minDigits: 9,
        maxDigits: 9),
    PhoneCountry(
        iso: 'IR',
        dialCode: '98',
        nameEn: 'Iran',
        nameUr: 'ایران',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'TR',
        dialCode: '90',
        nameEn: 'Turkey',
        nameUr: 'ترکیہ',
        minDigits: 10,
        maxDigits: 10),
    PhoneCountry(
        iso: 'QA',
        dialCode: '974',
        nameEn: 'Qatar',
        nameUr: 'قطر',
        minDigits: 8,
        maxDigits: 8),
    PhoneCountry(
        iso: 'OM',
        dialCode: '968',
        nameEn: 'Oman',
        nameUr: 'عمان',
        minDigits: 8,
        maxDigits: 8),
    PhoneCountry(
        iso: 'KW',
        dialCode: '965',
        nameEn: 'Kuwait',
        nameUr: 'کویت',
        minDigits: 8,
        maxDigits: 8),
    PhoneCountry(
        iso: 'BH',
        dialCode: '973',
        nameEn: 'Bahrain',
        nameUr: 'بحرین',
        minDigits: 8,
        maxDigits: 8),
    PhoneCountry(
        iso: 'MY',
        dialCode: '60',
        nameEn: 'Malaysia',
        nameUr: 'ملائیشیا',
        minDigits: 9,
        maxDigits: 10),
    PhoneCountry(
        iso: 'CN',
        dialCode: '86',
        nameEn: 'China',
        nameUr: 'چین',
        minDigits: 11,
        maxDigits: 11),
    PhoneCountry(
        iso: 'AU',
        dialCode: '61',
        nameEn: 'Australia',
        nameUr: 'آسٹریلیا',
        minDigits: 9,
        maxDigits: 9),
    PhoneCountry(
        iso: 'DE',
        dialCode: '49',
        nameEn: 'Germany',
        nameUr: 'جرمنی',
        minDigits: 10,
        maxDigits: 11),
  ];

  /// The picked country and the typed digits as one number: `+923001234567`.
  /// Returns '' while no digits are typed.
  static String join(PhoneCountry country, String typed) {
    final digits = nationalDigits(typed);
    return digits.isEmpty ? '' : '+${country.dialCode}$digits';
  }

  /// Only the digits, without a leading 0 (people often type `0300...`).
  static String nationalDigits(String typed) {
    final digits = typed.replaceAll(RegExp(r'\D'), '');
    return digits.replaceFirst(RegExp(r'^0+'), '');
  }

  /// The country a `+...` number belongs to, if it is one in [countries].
  static PhoneCountry? countryOf(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    PhoneCountry? best;
    for (final country in countries) {
      if (digits.startsWith(country.dialCode) &&
          (best == null || country.dialCode.length > best.dialCode.length)) {
        best = country;
      }
    }
    return best;
  }

  /// Why [number] (like `+923001234567`) is not a valid phone number, or null.
  static PhoneIssue? check(String number) {
    if (number.trim().isEmpty) return PhoneIssue.empty;

    final country = countryOf(number);
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (country == null) {
      // A number from a country that is not in the list: only check the length.
      if (digits.length < 8) return PhoneIssue.tooShort;
      if (digits.length > 15) return PhoneIssue.tooLong;
      return null;
    }

    final national = digits.substring(country.dialCode.length);
    if (national.isEmpty) return PhoneIssue.empty;
    if (country.iso == 'PK' &&
        (national.length != 10 || !national.startsWith('3'))) {
      return PhoneIssue.pakistanFormat;
    }
    if (national.length < country.minDigits) return PhoneIssue.tooShort;
    if (national.length > country.maxDigits) return PhoneIssue.tooLong;
    return null;
  }

  /// The English message the app translates (see `l10n/error_messages.dart`).
  static String message(PhoneIssue issue) {
    switch (issue) {
      case PhoneIssue.empty:
        return 'Phone number is required.';
      case PhoneIssue.tooShort:
        return 'Phone number is too short. Check the digits after the country code.';
      case PhoneIssue.tooLong:
        return 'Phone number is too long. Check the digits after the country code.';
      case PhoneIssue.pakistanFormat:
        return 'Phone number: a Pakistani mobile number has 10 digits and starts with 3, for example 300 1234567.';
    }
  }
}
