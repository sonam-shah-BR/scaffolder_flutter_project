import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'api/authorized_client.dart';
import 'api/tasknest_api.dart';
import 'api/tasks_api.dart';
import 'token_store.dart';

enum SessionStatus { loading, signedOut, signedIn }

/// Whether the user is signed in, and the token that proves it. The token is never logged.
class Session extends ChangeNotifier {
  Session({
    required this._api,
    required this._store,
    required this._httpClient,
  });

  final TaskNestApi _api;
  final TokenStore _store;
  final http.Client _httpClient;

  SessionStatus _status = SessionStatus.loading;
  String? _token;
  bool _expiredNotice = false;

  SessionStatus get status => _status;

  /// Sends a request with the stored token; any 401 it gets ends the session ([expire]).
  late final AuthorizedClient authorizedClient = AuthorizedClient(
    inner: _httpClient,
    token: () => _token,
    onUnauthorized: () => unawaited(expire()),
  );

  /// The task operations, sent through [authorizedClient] with the same address and timeout as sign-in.
  late final TasksApi tasks = TasksApi(
    client: authorizedClient,
    baseUrl: _api.baseUrl,
    timeout: _api.timeout,
  );

  /// Reads the stored token: one means signed in, none means signed out.
  Future<void> load() async {
    _token = await _store.read();
    _setStatus(
      _token == null ? SessionStatus.signedOut : SessionStatus.signedIn,
    );
  }

  /// Signs in through `POST /auth/login`; an accepted sign-in stores the token.
  Future<LoginResult> signIn(String email, String password) async {
    final result = await _api.login(email: email, password: password);
    if (result is LoginAccepted) {
      await _store.write(result.token);
      _token = result.token;
      _setStatus(SessionStatus.signedIn);
    }
    return result;
  }

  /// Removes the token and signs out.
  Future<void> logOut() async {
    await _store.delete();
    _token = null;
    _setStatus(SessionStatus.signedOut);
  }

  /// Ends the session after a refused request; Login then says `Session expired`.
  Future<void> expire() async {
    if (_status != SessionStatus.signedIn) return;
    _expiredNotice = true;
    await logOut();
  }

  /// `true` once after the session expired, so the notice is shown only once.
  bool takeExpiredNotice() {
    final notice = _expiredNotice;
    _expiredNotice = false;
    return notice;
  }

  void _setStatus(SessionStatus status) {
    _status = status;
    notifyListeners();
  }
}
