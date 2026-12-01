import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hello_scaffold/app.dart';
import 'package:hello_scaffold/login.dart';

/// A sign-in the test controls: it records every attempt and answers only when told to.
class _FakeSignIn implements SignIn {
  final List<(String, String)> attempts = [];
  Completer<bool> _answer = Completer<bool>();

  @override
  Future<bool> signIn(String username, String password) {
    attempts.add((username, password));
    _answer = Completer<bool>();
    return _answer.future;
  }

  void answer(bool accepted) => _answer.complete(accepted);
}

Finder get _username => find.widgetWithText(TextField, 'Username');
Finder get _password => find.widgetWithText(TextField, 'Password');
Finder get _logInButton => find.widgetWithText(FilledButton, 'Log in');

Future<void> _open(WidgetTester tester, SignIn signIn) =>
    tester.pumpWidget(HelloApp(signIn: signIn));

Future<void> _submit(
  WidgetTester tester, {
  required String username,
  required String password,
}) async {
  await tester.enterText(_username, username);
  await tester.enterText(_password, password);
  await tester.tap(_logInButton);
  await tester.pump();
}

bool _passwordHidden(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(of: _password, matching: find.byType(EditableText)),
    )
    .obscureText;

Future<void> _signInAsDemo(WidgetTester tester) async {
  await _open(tester, const StandInSignIn());
  await _submit(tester, username: 'demo', password: 'demo1234');
  await tester.pumpAndSettle(const Duration(seconds: 2));
}

void main() {
  testWidgets('AC-001: the app opens on the login screen', (tester) async {
    await _open(tester, _FakeSignIn());

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Log in')),
      findsOneWidget,
    );
    expect(_username, findsOneWidget);
    expect(_password, findsOneWidget);
    expect(_logInButton, findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Hello, World!'), findsNothing);
  });

  testWidgets('AC-002: an empty username is refused', (tester) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: '', password: 'secret');

    expect(find.text('Enter your username'), findsOneWidget);
    expect(signIn.attempts, isEmpty);
  });

  testWidgets('AC-002: a username of only spaces is refused', (tester) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: '   ', password: 'secret');

    expect(find.text('Enter your username'), findsOneWidget);
    expect(signIn.attempts, isEmpty);
  });

  testWidgets('AC-003: an empty password is refused', (tester) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: 'demo', password: '');

    expect(find.text('Enter your password'), findsOneWidget);
    expect(signIn.attempts, isEmpty);
  });

  testWidgets('AC-004: a username over 50 characters is refused', (
    tester,
  ) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: 'a' * 51, password: 'secret');

    expect(
      find.text('Username must be 50 characters or fewer'),
      findsOneWidget,
    );
    expect(signIn.attempts, isEmpty);
  });

  testWidgets('AC-004: a username of exactly 50 characters is accepted', (
    tester,
  ) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: 'a' * 50, password: 'secret');

    expect(find.text('Username must be 50 characters or fewer'), findsNothing);
    expect(signIn.attempts, hasLength(1));
  });

  testWidgets('AC-005: valid credentials open Home with a welcome', (
    tester,
  ) async {
    await _signInAsDemo(tester);

    expect(find.text('Welcome, demo!'), findsOneWidget);
    expect(_logInButton, findsNothing);
  });

  testWidgets('AC-005: the username is trimmed before signing in', (
    tester,
  ) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: '  demo  ', password: ' pw ');
    signIn.answer(true);
    await tester.pumpAndSettle();

    expect(signIn.attempts.single, ('demo', ' pw '));
    expect(find.text('Welcome, demo!'), findsOneWidget);
  });

  testWidgets('AC-006: refused credentials show an error and stay on login', (
    tester,
  ) async {
    await _open(tester, const StandInSignIn());

    await _submit(tester, username: 'demo', password: 'wrong');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Incorrect username or password'), findsOneWidget);
    expect(_logInButton, findsOneWidget);
    expect(find.textContaining('Welcome'), findsNothing);
    expect(tester.widget<TextField>(_username).enabled, isTrue);
  });

  testWidgets('AC-007: while signing in the button shows progress and '
      'ignores taps', (tester) async {
    final signIn = _FakeSignIn();
    await _open(tester, signIn);

    await _submit(tester, username: 'demo', password: 'demo1234');

    expect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(_logInButton, findsNothing);
    expect(tester.widget<TextField>(_username).enabled, isFalse);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(signIn.attempts, hasLength(1));

    signIn.answer(false);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-008: the password can be shown and hidden', (tester) async {
    await _open(tester, _FakeSignIn());
    expect(_passwordHidden(tester), isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(_passwordHidden(tester), isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(_passwordHidden(tester), isTrue);
  });

  testWidgets('AC-009: forgot password says reset is not available', (
    tester,
  ) async {
    await _open(tester, _FakeSignIn());

    await tester.tap(find.text('Forgot password?'));
    await tester.pump();

    expect(find.text('Password reset is not available yet.'), findsOneWidget);
    expect(_logInButton, findsOneWidget);
  });

  testWidgets('AC-010: Home opens the Hello screen', (tester) async {
    await _signInAsDemo(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Open greeting'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, World!'), findsOneWidget);
  });

  testWidgets('AC-011: Back from Home does not return to login', (
    tester,
  ) async {
    await _signInAsDemo(tester);

    expect(find.byType(BackButton), findsNothing);
    final popped = await tester
        .state<NavigatorState>(find.byType(Navigator))
        .maybePop();
    await tester.pumpAndSettle();

    expect(popped, isFalse);
    expect(find.text('Welcome, demo!'), findsOneWidget);
    expect(_logInButton, findsNothing);
  });
}
