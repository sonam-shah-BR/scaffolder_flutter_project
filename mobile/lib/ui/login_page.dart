import 'package:material_ui/material_ui.dart';

import '../login.dart';
import '../theme/tokens.dart';
import 'home_page.dart';

/// The first screen: a username and password form. Valid input is checked by [signIn]; when it is accepted the Home
/// screen replaces this one.
class LoginPage extends StatefulWidget {
  const LoginPage({required this.signIn, required this.title, super.key});

  final SignIn signIn;

  /// Passed on to the Home screen for the greeting screen it opens.
  final String title;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _passwordHidden = true;
  bool _busy = false;
  String? _refused;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _refused = null);
    if (!(_form.currentState?.validate() ?? false)) return;

    final username = _username.text.trim();
    setState(() => _busy = true);
    final accepted = await widget.signIn.signIn(username, _password.text);
    if (!mounted) return;

    if (accepted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomePage(username: username, title: widget.title),
        ),
      );
      return;
    }
    setState(() {
      _busy = false;
      _refused = 'Incorrect username or password';
    });
  }

  void _forgotPassword() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Password reset is not available yet.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final refused = _refused;
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text('Log in')),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.spaceLg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Tokens.sizeContent),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _username,
                    enabled: !_busy,
                    decoration: const InputDecoration(labelText: 'Username'),
                    textInputAction: TextInputAction.next,
                    validator: (value) => usernameError(value ?? ''),
                  ),
                  const SizedBox(height: Tokens.spaceMd),
                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: _passwordHidden,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        tooltip: _passwordHidden
                            ? 'Show password'
                            : 'Hide password',
                        icon: Icon(
                          _passwordHidden
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _passwordHidden = !_passwordHidden),
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (value) => passwordError(value ?? ''),
                  ),
                  if (refused != null) ...[
                    const SizedBox(height: Tokens.spaceMd),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        refused,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Tokens.spaceLg),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: Tokens.spaceMd,
                            child: CircularProgressIndicator(
                              semanticsLabel: 'Signing in',
                            ),
                          )
                        : const Text('Log in'),
                  ),
                  const SizedBox(height: Tokens.spaceSm),
                  TextButton(
                    onPressed: _busy ? null : _forgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
