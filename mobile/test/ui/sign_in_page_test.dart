import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../support/tasknest_fake.dart';

const String _couldNotSignIn = 'Could not sign in. Try again.';

Future<FakeTaskNest> _openLogin(WidgetTester tester) async {
  final api = FakeTaskNest();
  await startApp(tester, buildSession(api, MemoryTokenStore()));
  return api;
}

FilledButton _button(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton));

bool _passwordHidden(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(of: passwordField, matching: find.byType(EditableText)),
    )
    .obscureText;

void main() {
  testWidgets('AC-001: with no stored token the app opens on Login', (
    tester,
  ) async {
    await _openLogin(tester);

    expect(find.text('TaskNest'), findsOneWidget);
    expect(emailField, findsOneWidget);
    expect(passwordField, findsOneWidget);
    expect(signInButton, findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Forgot password?'), findsOneWidget);
    expect(myTasksTitle, findsNothing);
  });

  testWidgets('AC-002: an invalid email is refused without a request', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await submit(tester, email: 'demo@exam', password: validPassword);

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-003: an empty email is refused without a request', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await submit(tester, email: '', password: validPassword);

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-003: an email of only spaces is refused without a request', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await submit(tester, email: '   ', password: validPassword);

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-004: a 7-character password is refused without a request', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await submit(tester, email: validEmail, password: 'Abc@123');

    expect(find.text('Minimum 8 characters'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-005: an empty password is refused without a request', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await submit(tester, email: validEmail, password: '');

    expect(find.text('Minimum 8 characters'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-006: a valid email and an 8-character password send one '
      'sign-in request', (tester) async {
    final api = await _openLogin(tester);

    await submit(tester, email: '  $validEmail ', password: 'Abcd@123');
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email'), findsNothing);
    expect(find.text('Minimum 8 characters'), findsNothing);
    // Only sign-in requests: once signed in, `My tasks` loads its tasks (FEAT-003).
    expect(api.loginRequests, hasLength(1));
    final request = api.loginRequests.single;
    expect(request.method, 'POST');
    expect(request.url.toString(), '$testBaseUrl/auth/login');
    expect(request.headers['content-type'], startsWith('application/json'));
    expect(jsonDecode(request.body), {
      'email': validEmail,
      'password': 'Abcd@123',
    });
  });

  testWidgets('AC-007: while signing in the button shows progress and a '
      'second tap sends nothing', (tester) async {
    final api = await _openLogin(tester);
    final answer = Completer<http.Response>();
    api.handler = (_) => answer.future;

    await submit(tester, email: validEmail, password: validPassword);

    expect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.text('Sign in'), findsNothing);
    expect(_button(tester).onPressed, isNull);
    expect(tester.widget<TextFormField>(emailField).enabled, isFalse);

    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(api.requests, hasLength(1));

    answer.complete(loginAccepted());
    await tester.pumpAndSettle();
  });

  testWidgets('AC-008: refused credentials show Incorrect email or password '
      'and keep the email', (tester) async {
    final api = await _openLogin(tester);
    api.handler = (_) async =>
        errorResponse(401, 'UNAUTHORIZED', 'Bad credentials');

    await submit(tester, email: validEmail, password: validPassword);
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password'), findsOneWidget);
    expect(textIn(tester, emailField), validEmail);
    expect(_button(tester).onPressed, isNotNull);
    expect(myTasksTitle, findsNothing);
  });

  Future<void> expectCouldNotSignIn(
    WidgetTester tester,
    Future<http.Response> Function(http.Request request) handler, {
    Duration wait = Duration.zero,
  }) async {
    final api = await _openLogin(tester);
    api.handler = handler;

    await submit(tester, email: validEmail, password: validPassword);
    await tester.pump(wait);
    await tester.pumpAndSettle();

    expect(find.text(_couldNotSignIn), findsOneWidget);
    expect(textIn(tester, emailField), validEmail);
    expect(_button(tester).onPressed, isNotNull);
    expect(myTasksTitle, findsNothing);
  }

  testWidgets('AC-009: a 400 shows Could not sign in', (tester) async {
    await expectCouldNotSignIn(
      tester,
      (_) async => errorResponse(400, 'VALIDATION_ERROR', 'Invalid input'),
    );
  });

  testWidgets('AC-009: a server error shows Could not sign in', (tester) async {
    await expectCouldNotSignIn(
      tester,
      (_) async => errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
    );
  });

  testWidgets('AC-009: a timeout shows Could not sign in', (tester) async {
    await expectCouldNotSignIn(
      tester,
      (_) => Completer<http.Response>().future,
      wait: const Duration(seconds: 16),
    );
  });

  testWidgets('AC-009: no connection shows Could not sign in', (tester) async {
    await expectCouldNotSignIn(
      tester,
      (_) async => throw http.ClientException('Connection failed'),
    );
  });

  testWidgets('AC-009: a 200 without a token shows Could not sign in', (
    tester,
  ) async {
    await expectCouldNotSignIn(
      tester,
      (_) async => jsonResponse(200, {'token': ''}),
    );
  });

  testWidgets('AC-010: accepted credentials open My tasks', (tester) async {
    await _openLogin(tester);

    await signInThroughForm(tester);

    expect(myTasksTitle, findsOneWidget);
    expect(signInButton, findsNothing);
  });

  testWidgets('AC-011: the password can be shown and hidden', (tester) async {
    await _openLogin(tester);

    expect(_passwordHidden(tester), isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(_passwordHidden(tester), isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(_passwordHidden(tester), isTrue);
  });

  testWidgets('AC-012: Forgot password shows its message and stays on Login', (
    tester,
  ) async {
    final api = await _openLogin(tester);

    await tester.tap(find.text('Forgot password?'));
    await tester.pump();

    expect(find.text('Password reset is not available yet.'), findsOneWidget);
    expect(signInButton, findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('AC-022: Login follows a 200% system text size without '
      'overflow', (tester) async {
    final api = await _openLogin(tester);
    final normalHeight = tester.getSize(find.text('TaskNest')).height;

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.text('TaskNest')).height,
      greaterThan(normalHeight * 1.5),
    );
    expect(tester.takeException(), isNull);

    await tester.enterText(emailField, validEmail);
    await tester.enterText(passwordField, validPassword);
    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(api.loginRequests, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
