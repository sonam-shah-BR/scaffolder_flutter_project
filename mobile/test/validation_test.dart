import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/validation.dart';

void main() {
  group('emailError', () {
    test('rejects an empty email', () {
      expect(emailError(''), 'Enter a valid email');
    });

    test('rejects an email of only spaces', () {
      expect(emailError('   '), 'Enter a valid email');
    });

    test('rejects an email without a dot in the domain', () {
      expect(emailError('demo@exam'), 'Enter a valid email');
    });

    test('rejects an email without an @', () {
      expect(emailError('demo.example.com'), 'Enter a valid email');
    });

    test('rejects an email with two @', () {
      expect(emailError('demo@@example.com'), 'Enter a valid email');
    });

    test('rejects an email with a space inside', () {
      expect(emailError('de mo@example.com'), 'Enter a valid email');
    });

    test('accepts a valid email', () {
      expect(emailError('demo@example.com'), isNull);
    });

    test('accepts a valid email with surrounding spaces', () {
      expect(emailError('  demo@example.com  '), isNull);
    });
  });

  group('passwordError', () {
    test('rejects an empty password', () {
      expect(passwordError(''), 'Minimum 8 characters');
    });

    test('rejects 7 characters', () {
      expect(passwordError('a' * 7), 'Minimum 8 characters');
    });

    test('accepts exactly 8 characters', () {
      expect(passwordError('a' * minPasswordLength), isNull);
    });

    test('does not trim: 8 spaces are 8 characters', () {
      expect(passwordError(' ' * 8), isNull);
    });
  });
}
