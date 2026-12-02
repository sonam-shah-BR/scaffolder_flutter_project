/// The documented TaskNest server (`servers` in `.ai/api/tasknest-api/openapi.yaml`).
const String defaultApiBaseUrl = 'https://api.tasknest.example.com/v1';

/// The TaskNest API address, set at build time with `--dart-define=TASKNEST_API_URL=...` (see `.env.example`).
const String _configuredApiBaseUrl = String.fromEnvironment(
  'TASKNEST_API_URL',
  defaultValue: defaultApiBaseUrl,
);

const Set<String> _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

/// The API base URL from [value] (the configured one by default). It must be an absolute `https` address; plain `http`
/// is allowed only for a development server on this machine or the Android emulator's host. Anything else is refused
/// with an [ArgumentError] instead of being used.
Uri apiBaseUrl([String value = _configuredApiBaseUrl]) {
  final uri = Uri.tryParse(value);
  final usable =
      uri != null &&
      uri.hasAuthority &&
      uri.host.isNotEmpty &&
      (uri.scheme == 'https' ||
          (uri.scheme == 'http' && _localHosts.contains(uri.host)));
  if (!usable) {
    throw ArgumentError.value(
      value,
      'TASKNEST_API_URL',
      'must be an https address (http only for a local development server)',
    );
  }
  return uri;
}
