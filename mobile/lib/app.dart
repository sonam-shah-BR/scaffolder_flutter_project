import 'package:material_ui/material_ui.dart';

import 'login.dart';
import 'theme/app_theme.dart';
import 'ui/login_page.dart';

const String appTitle = 'Hello Scaffold';

/// The application: a [MaterialApp] themed from the design tokens (light and dark, following the device) around the
/// first screen, the login screen. [signIn] checks the credentials (the local stand-in unless a test passes its own).
class HelloApp extends StatelessWidget {
  const HelloApp({this.signIn = const StandInSignIn(), super.key});

  final SignIn signIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: LoginPage(signIn: signIn, title: appTitle),
    );
  }
}
