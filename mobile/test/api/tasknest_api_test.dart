import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/api/tasknest_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/tasknest_fake.dart';

TaskNestApi _api(Future<http.Response> Function(http.Request) handler) =>
    TaskNestApi(client: MockClient(handler), baseUrl: testBaseUrl);

Future<LoginResult> _login(
  Future<http.Response> Function(http.Request) handler,
) => _api(handler).login(email: validEmail, password: validPassword);

void main() {
  test('200 with a token is accepted and carries the token', () async {
    final result = await _login((_) async => loginAccepted());

    expect(result, isA<LoginAccepted>());
    expect((result as LoginAccepted).token, testToken);
  });

  test('posts the documented LoginRequest to /auth/login', () async {
    late http.Request sent;
    await _login((request) async {
      sent = request;
      return loginAccepted();
    });

    expect(sent.method, 'POST');
    expect(sent.url.toString(), '$testBaseUrl/auth/login');
    expect(sent.body, '{"email":"$validEmail","password":"$validPassword"}');
  });

  test('401 is refused', () async {
    final result = await _login(
      (_) async => errorResponse(401, 'UNAUTHORIZED', 'Bad credentials'),
    );

    expect(result, isA<LoginRefused>());
  });

  test('400 fails', () async {
    final result = await _login(
      (_) async => errorResponse(400, 'VALIDATION_ERROR', 'Invalid input'),
    );

    expect(result, isA<LoginFailed>());
  });

  test('a server error fails', () async {
    final result = await _login(
      (_) async => errorResponse(500, 'SERVER_ERROR', 'Unexpected error'),
    );

    expect(result, isA<LoginFailed>());
  });

  test('no connection fails', () async {
    final result = await _login(
      (_) async => throw http.ClientException('Connection failed'),
    );

    expect(result, isA<LoginFailed>());
  });

  test('a request slower than the timeout fails', () async {
    final api = TaskNestApi(
      client: MockClient((_) => Completer<http.Response>().future),
      baseUrl: testBaseUrl,
      timeout: const Duration(milliseconds: 10),
    );

    final result = await api.login(email: validEmail, password: validPassword);

    expect(result, isA<LoginFailed>());
  });

  test('200 with a missing token fails', () async {
    final result = await _login(
      (_) async => jsonResponse(200, {'user': <String, Object>{}}),
    );

    expect(result, isA<LoginFailed>());
  });

  test('200 with an empty token fails', () async {
    final result = await _login((_) async => jsonResponse(200, {'token': ''}));

    expect(result, isA<LoginFailed>());
  });

  test('200 with a body that is not JSON fails', () async {
    final result = await _login((_) async => http.Response('<html>', 200));

    expect(result, isA<LoginFailed>());
  });

  test('200 with a JSON body that is not an object fails', () async {
    final result = await _login((_) async => jsonResponse(200, ['token']));

    expect(result, isA<LoginFailed>());
  });

  test('keeps the base path when the base URL ends with a slash', () async {
    late Uri sent;
    await TaskNestApi(
      client: MockClient((request) async {
        sent = request.url;
        return loginAccepted();
      }),
      baseUrl: Uri.parse('https://api.tasknest.example.com/v1/'),
    ).login(email: validEmail, password: validPassword);

    expect(sent.toString(), 'https://api.tasknest.example.com/v1/auth/login');
  });
}
