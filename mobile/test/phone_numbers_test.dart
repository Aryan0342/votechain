import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/authentication/domain/phone_numbers.dart';

void main() {
  test('Pakistani mobile numbers need 10 digits starting with 3', () {
    expect(PhoneNumbers.check('+923001234567'), isNull);
    expect(PhoneNumbers.check('+92300123456'), PhoneIssue.pakistanFormat);
    expect(PhoneNumbers.check('+9230012345678'), PhoneIssue.pakistanFormat);
    expect(PhoneNumbers.check('+921001234567'), PhoneIssue.pakistanFormat);
  });

  test('other countries are checked by length', () {
    expect(PhoneNumbers.check('+971501234567'), isNull);
    expect(PhoneNumbers.check('+97150123'), PhoneIssue.tooShort);
    expect(PhoneNumbers.check('+9715012345678'), PhoneIssue.tooLong);
    expect(PhoneNumbers.check('+441234567890'), isNull);
  });

  test('empty numbers are rejected and a leading 0 is dropped', () {
    expect(PhoneNumbers.check(''), PhoneIssue.empty);
    expect(PhoneNumbers.check('+92'), PhoneIssue.empty);
    expect(PhoneNumbers.join(PhoneNumbers.pakistan, '0300 1234567'),
        '+923001234567');
    expect(PhoneNumbers.join(PhoneNumbers.pakistan, ''), '');
  });

  test('the backend pattern accepts every valid number', () {
    final backend = RegExp(r'^\+?[0-9\s-]{10,20}$');
    for (final country in PhoneNumbers.countries) {
      final number =
          '+${country.dialCode}${'3' * country.minDigits}';
      expect(backend.hasMatch(number), isTrue, reason: number);
    }
  });
}
