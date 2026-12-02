import 'package:http/http.dart' as http;

/// The client every authenticated TaskNest request goes through (`bearerAuth`): it adds the stored token as
/// `Authorization: Bearer <token>` and reports a 401 through [onUnauthorized], which ends the session.
class AuthorizedClient extends http.BaseClient {
  AuthorizedClient({
    required this.inner,
    required this.token,
    required this.onUnauthorized,
  });

  final http.Client inner;

  /// The stored token, or `null` when signed out.
  final String? Function() token;

  final void Function() onUnauthorized;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final current = token();
    if (current != null) request.headers['Authorization'] = 'Bearer $current';
    final response = await inner.send(request);
    if (response.statusCode == 401) onUnauthorized();
    return response;
  }
}
