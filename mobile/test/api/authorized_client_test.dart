import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/api/authorized_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/tasknest_fake.dart';

void main() {
  late List<http.Request> sent;
  late int refusals;
  late int status;

  AuthorizedClient client(String? token) => AuthorizedClient(
    inner: MockClient((request) async {
      sent.add(request);
      return errorResponse(status, 'CODE', 'message');
    }),
    token: () => token,
    onUnauthorized: () => refusals++,
  );

  setUp(() {
    sent = [];
    refusals = 0;
    status = 200;
  });

  test('sends the stored token as a bearer token', () async {
    await client(testToken).get(Uri.parse('$testBaseUrl/tasks'));

    expect(sent.single.headers['authorization'], 'Bearer $testToken');
  });

  test('sends no authorization header without a token', () async {
    await client(null).get(Uri.parse('$testBaseUrl/tasks'));

    expect(sent.single.headers.containsKey('authorization'), isFalse);
  });

  test('a 401 reports the session as refused', () async {
    status = 401;

    final response = await client(testToken)
        .get(Uri.parse('$testBaseUrl/tasks'));

    expect(response.statusCode, 401);
    expect(refusals, 1);
  });

  test('a 404 or 500 does not end the session', () async {
    status = 404;
    await client(testToken).get(Uri.parse('$testBaseUrl/tasks/1'));
    status = 500;
    await client(testToken).get(Uri.parse('$testBaseUrl/tasks'));

    expect(refusals, 0);
  });
}
