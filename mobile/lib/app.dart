import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'session.dart';
import 'theme/app_theme.dart';
import 'ui/login_page.dart';
import 'ui/my_tasks_page.dart';

const String appTitle = 'Hello Scaffold';

/// The application: a [MaterialApp] themed from the design tokens (light and dark, following the device). Its one
/// root screen follows [session]: a loading state while the stored token is read, then Login when signed out or
/// `My tasks` when signed in. Because the root screen is swapped, not pushed, Back never moves between them.
class HelloApp extends StatefulWidget {
  const HelloApp({required this.session, super.key});

  final Session session;

  @override
  State<HelloApp> createState() => _HelloAppState();
}

class _HelloAppState extends State<HelloApp> {
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messenger =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSessionChanged);
    unawaited(widget.session.load());
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    final messenger = _messenger.currentState;
    switch (widget.session.status) {
      case SessionStatus.signedOut:
        _navigator.currentState?.popUntil((route) => route.isFirst);
        if (widget.session.takeExpiredNotice()) {
          messenger
            ?..clearSnackBars()
            ..showSnackBar(const SnackBar(content: Text('Session expired')));
        }
      case SessionStatus.signedIn:
        messenger?.clearSnackBars();
      case SessionStatus.loading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      navigatorKey: _navigator,
      scaffoldMessengerKey: _messenger,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: ListenableBuilder(
        listenable: widget.session,
        builder: (context, _) => switch (widget.session.status) {
          SessionStatus.loading => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(semanticsLabel: 'Loading'),
            ),
          ),
          SessionStatus.signedOut => LoginPage(session: widget.session),
          SessionStatus.signedIn => MyTasksPage(
            session: widget.session,
            title: appTitle,
          ),
        },
      ),
    );
  }
}
