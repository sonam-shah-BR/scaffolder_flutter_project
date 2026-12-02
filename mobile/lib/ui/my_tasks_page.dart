import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../session.dart';
import 'hello_page.dart';

enum _MenuAction { logOut, openGreeting }

/// The signed-in screen: the `My tasks` top bar and its overflow menu. The task list itself is a later feature, so
/// the body is empty for now.
class MyTasksPage extends StatelessWidget {
  const MyTasksPage({required this.session, required this.title, super.key});

  final Session session;

  /// The title of the greeting screen it opens.
  final String title;

  void _choose(BuildContext context, _MenuAction action) {
    switch (action) {
      case _MenuAction.logOut:
        unawaited(session.logOut());
      case _MenuAction.openGreeting:
        unawaited(
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => HelloPage(title: title)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Semantics(header: true, child: const Text('My tasks')),
        actions: [
          PopupMenuButton<_MenuAction>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_horiz),
            onSelected: (action) => _choose(context, action),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _MenuAction.logOut, child: Text('Log out')),
              PopupMenuItem(
                value: _MenuAction.openGreeting,
                child: Text('Open greeting'),
              ),
            ],
          ),
        ],
      ),
      body: const SizedBox.shrink(),
    );
  }
}
