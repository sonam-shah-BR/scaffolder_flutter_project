import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'api/tasknest_api.dart';
import 'app.dart';
import 'config.dart';
import 'session.dart';
import 'token_store.dart';

// Only start-up lives here (it is left out of the coverage count): everything else is in files the tests load.
void main() {
  final client = http.Client();
  runApp(
    HelloApp(
      session: Session(
        api: TaskNestApi(client: client, baseUrl: apiBaseUrl()),
        store: SecureTokenStore(),
        httpClient: client,
      ),
    ),
  );
}
