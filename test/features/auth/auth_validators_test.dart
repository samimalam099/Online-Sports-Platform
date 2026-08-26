import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/auth/presentation/utils/auth_validators.dart';

void main() {
  group('AuthValidators Tests', () {
    test(
        'validatePhone returns null for valid 10-digit Indian numbers starting with 6-9',
        () {
      expect(AuthValidators.validatePhone('9876543210'), isNull);
      expect(AuthValidators.validatePhone('8123456789'), isNull);
      expect(AuthValidators.validatePhone('7012345678'), isNull);
      expect(AuthValidators.validatePhone('6999999999'), isNull);
    });

    test('validatePhone returns error for invalid phone numbers', () {
      expect(AuthValidators.validatePhone(''),
          equals('Mobile number is required'));
      expect(AuthValidators.validatePhone('12345'),
          equals('Enter a valid 10-digit mobile number'));
      expect(AuthValidators.validatePhone('5876543210'),
          equals('Mobile number must start with 6, 7, 8 or 9'));
    });

    test('validateOtp returns null for exactly 6 digits', () {
      expect(AuthValidators.validateOtp('123456'), isNull);
      expect(AuthValidators.validateOtp('000000'), isNull);
    });

    test('validateOtp returns error for non-6 digit inputs', () {
      expect(AuthValidators.validateOtp(''), equals('OTP is required'));
      expect(AuthValidators.validateOtp('12345'),
          equals('OTP must be exactly 6 digits'));
      expect(AuthValidators.validateOtp('1234567'),
          equals('OTP must be exactly 6 digits'));
      expect(AuthValidators.validateOtp('abcdef'),
          equals('OTP must be exactly 6 digits'));
    });

    test('validateName validates full name string', () {
      expect(AuthValidators.validateName('Rahul Sharma'), isNull);
      expect(AuthValidators.validateName(''), equals('Full name is required'));
      expect(AuthValidators.validateName('A'),
          equals('Name must be at least 2 characters long'));
    });

    test('validateEmail validates optional email', () {
      expect(AuthValidators.validateEmail(''), isNull);
      expect(AuthValidators.validateEmail('user@sports.com'), isNull);
      expect(AuthValidators.validateEmail('invalid-email'),
          equals('Please enter a valid email address'));
    });
  });
}
