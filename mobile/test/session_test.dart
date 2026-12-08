import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/tasknest_fake.dart';

void main() {
  testWidgets('AC-013: a stored token skips Login after a restart', (
    tester,
  ) async {
    final api = FakeTaskNest();
    final store = MemoryTokenStore();
    await startApp(tester, buildSession(api, store));
    await signInThroughForm(tester);

    await restartApp(tester, api, store);

    expect(myTasksTitle, findsOneWidget);
    expect(signInButton, findsNothing);
    expect(store.token, testToken);
  });

  testWidgets('AC-016: after logout a restart opens Login', (tester) async {
    final api = FakeTaskNest();
    final store = MemoryTokenStore(testToken);
    await startApp(tester, buildSession(api, store));
    await chooseMenuItem(tester, 'Log out');

    await restartApp(tester, api, store);

    expect(signInButton, findsOneWidget);
    expect(myTasksTitle, findsNothing);
    expect(store.token, isNull);
  });

  testWidgets('AC-019: a 401 after login opens Login with Session expired', (
    tester,
  ) async {
    final api = FakeTaskNest();
    final session = buildSession(api, MemoryTokenStore(testToken));
    await startApp(tester, session);
    api.handler = (_) async =>
        errorResponse(401, 'UNAUTHORIZED', 'Missing or expired token');

    final response = await session.authorizedClient.get(
      Uri.parse('$testBaseUrl/tasks'),
    );
    await tester.pumpAndSettle();

    expect(response.statusCode, 401);
    // The last request is this test's own; `My tasks` sent its first-page request before it.
    expect(api.requests.last.headers['authorization'], 'Bearer $testToken');
    expect(signInButton, findsOneWidget);
    expect(myTasksTitle, findsNothing);
    expect(find.text('Session expired'), findsOneWidget);
  });

  testWidgets('AC-019: a 401 while the Hello screen is open also opens Login '
      'with Session expired', (tester) async {
    final api = FakeTaskNest();
    final session = buildSession(api, MemoryTokenStore(testToken));
    await startApp(tester, session);
    await chooseMenuItem(tester, 'Open greeting');
    api.handler = (_) async =>
        errorResponse(401, 'UNAUTHORIZED', 'Missing or expired token');

    await session.authorizedClient.get(Uri.parse('$testBaseUrl/tasks'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, World!'), findsNothing);
    expect(signInButton, findsOneWidget);
    expect(find.text('Session expired'), findsOneWidget);
  });

  testWidgets('AC-019: a request that is not refused keeps the session', (
    tester,
  ) async {
    final api = FakeTaskNest();
    final session = buildSession(api, MemoryTokenStore(testToken));
    await startApp(tester, session);
    api.handler = (_) async =>
        errorResponse(500, 'SERVER_ERROR', 'Unexpected error');

    await session.authorizedClient.get(Uri.parse('$testBaseUrl/tasks'));
    await tester.pumpAndSettle();

    expect(myTasksTitle, findsOneWidget);
    expect(find.text('Session expired'), findsNothing);
  });

  testWidgets('AC-020: after a session expires a restart opens Login', (
    tester,
  ) async {
    final api = FakeTaskNest();
    final store = MemoryTokenStore(testToken);
    final session = buildSession(api, store);
    await startApp(tester, session);
    api.handler = (_) async =>
        errorResponse(401, 'UNAUTHORIZED', 'Missing or expired token');
    await session.authorizedClient.get(Uri.parse('$testBaseUrl/tasks'));
    await tester.pumpAndSettle();

    await restartApp(tester, api, store);

    expect(store.token, isNull);
    expect(signInButton, findsOneWidget);
    expect(myTasksTitle, findsNothing);
  });

  testWidgets('AC-023: the password and the token are never logged', (
    tester,
  ) async {
    final logged = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logged.add(message);
    };
    addTearDown(() => debugPrint = originalDebugPrint);

    final api = FakeTaskNest();
    await startApp(tester, buildSession(api, MemoryTokenStore()));
    const wrongPassword = 'Wrong@9876';
    api.handler = (_) async =>
        errorResponse(401, 'UNAUTHORIZED', 'Bad credentials');
    await submit(tester, email: validEmail, password: wrongPassword);
    await tester.pumpAndSettle();
    api.handler = (_) async => loginAccepted();
    await submit(tester, email: validEmail, password: validPassword);
    await tester.pumpAndSettle();
    await chooseMenuItem(tester, 'Log out');

    expect(myTasksTitle, findsNothing);
    final everything = logged.join('\n');
    expect(everything, isNot(contains(wrongPassword)));
    expect(everything, isNot(contains(validPassword)));
    expect(everything, isNot(contains(testToken)));
  });
}
