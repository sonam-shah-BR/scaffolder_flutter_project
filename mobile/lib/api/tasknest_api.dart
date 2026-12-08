import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// [path] (and [query], if any) under the API's [baseUrl], which may end in `/` or not.
Uri apiEndpoint(Uri baseUrl, String path, [Map<String, String>? query]) {
  final base = baseUrl.path.endsWith('/')
      ? baseUrl.path.substring(0, baseUrl.path.length - 1)
      : baseUrl.path;
  return baseUrl.replace(path: '$base$path', queryParameters: query);
}

/// What `POST /auth/login` came to.
sealed class LoginResult {
  const LoginResult();
}

/// 200 with a `LoginResponse` that carries a token.
final class LoginAccepted extends LoginResult {
  const LoginAccepted(this.token);

  final String token;
}

/// 401: bad credentials.
final class LoginRefused extends LoginResult {
  const LoginRefused();
}

/// 400, any other status, a timeout, no connection, or a 200 whose body is not a documented `LoginResponse`.
final class LoginFailed extends LoginResult {
  const LoginFailed();
}

/// The TaskNest API (`.ai/api/tasknest-api/`). Only the operations FEAT-002 lists live here: `POST /auth/login`.
class TaskNestApi {
  TaskNestApi({
    required this.client,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client client;
  final Uri baseUrl;

  /// How long a request may take before it counts as failed.
  final Duration timeout;

  Uri _endpoint(String path) => apiEndpoint(baseUrl, path);

  /// `POST /auth/login` with a `LoginRequest`. Never throws: every outcome is a [LoginResult].
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final http.Response response;
    try {
      response = await client
          .post(
            _endpoint('/auth/login'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(timeout);
    } on TimeoutException {
      return const LoginFailed();
    } on http.ClientException {
      return const LoginFailed();
    }

    return switch (response.statusCode) {
      200 => _parseLoginResponse(response.body),
      401 => const LoginRefused(),
      _ => const LoginFailed(),
    };
  }

  /// Narrows a 200 body to a `LoginResponse` token; anything else is a failure, not a crash.
  static LoginResult _parseLoginResponse(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return const LoginFailed();
    }
    if (decoded case {'token': final String token} when token.isNotEmpty) {
      return LoginAccepted(token);
    }
    return const LoginFailed();
  }
}
