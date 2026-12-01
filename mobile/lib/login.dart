/// The longest username that is accepted, counted after trimming.
const int maxUsernameLength = 50;

/// The message for an unusable [username], or `null` when it can be used. Surrounding spaces are ignored. The length
/// is counted in Unicode code points, so an emoji counts as one character, not two UTF-16 units.
String? usernameError(String username) {
  final trimmed = username.trim();
  if (trimmed.isEmpty) return 'Enter your username';
  if (trimmed.runes.length > maxUsernameLength) {
    return 'Username must be 50 characters or fewer';
  }
  return null;
}

/// The message for an unusable [password], or `null` when it can be used. A password is never trimmed.
String? passwordError(String password) =>
    password.isEmpty ? 'Enter your password' : null;

/// Checks a username and password; `true` when they are accepted.
abstract interface class SignIn {
  Future<bool> signIn(String username, String password);
}

/// The local stand-in sign-in used until a real sign-in service exists: it accepts only the demo user, after [delay]
/// so the loading state is visible.
class StandInSignIn implements SignIn {
  const StandInSignIn({this.delay = const Duration(seconds: 1)});

  static const String _demoUsername = 'demo';
  static const String _demoPassword = 'demo1234';

  final Duration delay;

  @override
  Future<bool> signIn(String username, String password) async {
    await Future<void>.delayed(delay);
    return username == _demoUsername && password == _demoPassword;
  }
}
