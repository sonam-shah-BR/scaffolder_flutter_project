import 'package:material_ui/material_ui.dart';

import '../api/tasknest_api.dart';
import '../session.dart';
import '../theme/tokens.dart';
import '../validation.dart';

/// Login: email and password, checked on `Sign in`, then sent to the TaskNest API through [session]. When the sign-in
/// is accepted the session changes and the app shows `My tasks` in place of this screen.
class LoginPage extends StatefulWidget {
  const LoginPage({required this.session, super.key});

  final Session session;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _passwordHidden = true;
  bool _busy = false;
  String? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _failure = null);
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _busy = true);
    final result = await widget.session.signIn(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;

    setState(() {
      _busy = false;
      _failure = switch (result) {
        LoginAccepted() => null,
        LoginRefused() => 'Incorrect email or password',
        LoginFailed() => 'Could not sign in. Try again.',
      };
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
    final theme = Theme.of(context);
    final failure = _failure;
    return Scaffold(
      body: SafeArea(
        child: Center(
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
                    Semantics(
                      header: true,
                      child: Text(
                        'TaskNest',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: Tokens.fontWeightSemibold,
                        ),
                      ),
                    ),
                    const SizedBox(height: Tokens.spaceXl),
                    TextFormField(
                      controller: _email,
                      enabled: !_busy,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      validator: (value) => emailError(value ?? ''),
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
                          onPressed: () => setState(
                            () => _passwordHidden = !_passwordHidden,
                          ),
                        ),
                      ),
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) => passwordError(value ?? ''),
                    ),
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
                          : const Text('Sign in'),
                    ),
                    if (failure != null) ...[
                      const SizedBox(height: Tokens.spaceMd),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          failure,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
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
      ),
    );
  }
}
