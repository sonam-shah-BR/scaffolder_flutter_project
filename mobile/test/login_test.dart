import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/login.dart';

void main() {
  group('usernameError', () {
    test('rejects an empty username', () {
      expect(usernameError(''), 'Enter your username');
    });

    test('rejects a username of only spaces', () {
      expect(usernameError('   '), 'Enter your username');
    });

    test('accepts 1 character', () {
      expect(usernameError('a'), isNull);
    });

    test('accepts 50 characters', () {
      expect(usernameError('a' * maxUsernameLength), isNull);
    });

    test('rejects 51 characters', () {
      expect(
        usernameError('a' * (maxUsernameLength + 1)),
        'Username must be 50 characters or fewer',
      );
    });

    test('counts an emoji as one character (accepts 50)', () {
      expect(usernameError('\u{1F600}' * maxUsernameLength), isNull);
    });

    test('counts an emoji as one character (rejects 51)', () {
      expect(
        usernameError('\u{1F600}' * (maxUsernameLength + 1)),
        'Username must be 50 characters or fewer',
      );
    });

    test('measures the length after trimming', () {
      expect(usernameError('  ${'a' * maxUsernameLength}  '), isNull);
    });
  });

  group('passwordError', () {
    test('rejects an empty password', () {
      expect(passwordError(''), 'Enter your password');
    });

    test('accepts a password of only spaces (it is not trimmed)', () {
      expect(passwordError(' '), isNull);
    });
  });

  group('StandInSignIn', () {
    const signIn = StandInSignIn(delay: Duration.zero);

    test('accepts the demo user', () async {
      expect(await signIn.signIn('demo', 'demo1234'), isTrue);
    });

    test('refuses a wrong password', () async {
      expect(await signIn.signIn('demo', 'wrong'), isFalse);
    });

    test('refuses an unknown user', () async {
      expect(await signIn.signIn('someone', 'demo1234'), isFalse);
    });
  });
}
