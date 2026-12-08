import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/api/tasknest_api.dart';
import 'package:hello_scaffold/app.dart';
import 'package:hello_scaffold/session.dart';
import 'package:hello_scaffold/token_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Values the tests sign in with. The token stands in for the documented `LoginResponse.token`.
const String testToken = 'test.jwt.token-7f3a';
const String validEmail = 'demo@example.com';
const String validPassword = 'Demo@1234';
final Uri testBaseUrl = Uri.parse('https://api.tasknest.example.com/v1');

/// A token store that keeps the token in memory, so a "restart" can reuse it.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async => token = null;
}

/// A JSON response with a documented status and body.
http.Response jsonResponse(int status, Object body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// `POST /auth/login` 200: `LoginResponse` (token, user).
http.Response loginAccepted() => jsonResponse(200, {
  'token': testToken,
  'user': {
    'id': '3fa85f64-5717-4562-b3fc-2c963f66afa6',
    'name': 'Demo User',
    'email': validEmail,
  },
});

/// A documented `Error` body (code, message) with [status]: 400, 401 or 500.
http.Response errorResponse(int status, String code, String message) =>
    jsonResponse(status, {'code': code, 'message': message});

/// A documented `Task`. [dueDate] is a `date` (`2026-12-05`) or `null` for none.
Map<String, Object?> taskJson({
  required String id,
  required String title,
  String status = 'open',
  String? dueDate,
}) => {
  'id': id,
  'title': title,
  'description': 'Details of $title',
  'dueDate': ?dueDate,
  'status': status,
  'createdAt': '2026-12-01T09:00:00Z',
};

/// `GET /tasks` 200: a documented `TaskPage`.
http.Response taskPageResponse(
  List<Map<String, Object?>> items, {
  int page = 1,
  int limit = 20,
  int? total,
}) => jsonResponse(200, {
  'items': items,
  'page': page,
  'limit': limit,
  'total': total ?? items.length,
});

/// Whether [request] is `GET /tasks`.
bool isListTasks(http.Request request) =>
    request.method == 'GET' && request.url.path.endsWith('/tasks');

/// Whether [request] is `PATCH /tasks/{taskId}`.
bool isUpdateTask(http.Request request) =>
    request.method == 'PATCH' && request.url.path.contains('/tasks/');

/// The default answers: an accepted sign-in, and an empty task list.
Future<http.Response> defaultAnswer(http.Request request) async =>
    isListTasks(request) ? taskPageResponse(const []) : loginAccepted();

/// A stand-in for the TaskNest API: it records every request and answers with [handler].
class FakeTaskNest {
  final List<http.Request> requests = [];

  /// How the next request is answered. Defaults to [defaultAnswer].
  Future<http.Response> Function(http.Request request) handler = defaultAnswer;

  late final http.Client client = MockClient((request) {
    requests.add(request);
    return handler(request);
  });

  List<http.Request> get loginRequests =>
      requests.where((r) => r.url.path.endsWith('/auth/login')).toList();

  List<http.Request> get listRequests => requests.where(isListTasks).toList();

  List<http.Request> get updateRequests =>
      requests.where(isUpdateTask).toList();
}

Session buildSession(FakeTaskNest api, TokenStore store) => Session(
  api: TaskNestApi(client: api.client, baseUrl: testBaseUrl),
  store: store,
  httpClient: api.client,
);

/// Starts the app on [session] and waits until its first screen settles.
Future<void> startApp(WidgetTester tester, Session session) async {
  await tester.pumpWidget(HelloApp(session: session));
  await tester.pumpAndSettle();
}

/// Closes the running app and starts it again with a new session on the same [store], as a relaunch would.
Future<Session> restartApp(
  WidgetTester tester,
  FakeTaskNest api,
  TokenStore store,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final session = buildSession(api, store);
  await startApp(tester, session);
  return session;
}

Finder get emailField => find.widgetWithText(TextFormField, 'Email');
Finder get passwordField => find.widgetWithText(TextFormField, 'Password');
Finder get signInButton => find.widgetWithText(FilledButton, 'Sign in');
Finder get myTasksTitle => find.text('My tasks');
Finder get moreOptions => find.byTooltip('More options');

/// Types [email] and [password] and taps `Sign in`, without waiting for the answer.
Future<void> submit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(emailField, email);
  await tester.enterText(passwordField, password);
  await tester.tap(signInButton);
  await tester.pump();
}

/// Signs in through the form with valid credentials and waits for `My tasks`.
Future<void> signInThroughForm(WidgetTester tester) async {
  await submit(tester, email: validEmail, password: validPassword);
  await tester.pumpAndSettle();
}

/// Opens the overflow menu and taps [item].
Future<void> chooseMenuItem(WidgetTester tester, String item) async {
  await tester.tap(moreOptions);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

/// Presses the system Back button; `true` when a screen was popped.
Future<bool> pressBack(WidgetTester tester) async {
  final popped = await tester
      .state<NavigatorState>(find.byType(Navigator))
      .maybePop();
  await tester.pumpAndSettle();
  return popped;
}

String textIn(WidgetTester tester, Finder field) =>
    tester.widget<TextFormField>(field).controller!.text;
