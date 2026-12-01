import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'hello_card.dart';
import 'hello_page.dart';

/// The screen after signing in: a welcome for [username] and a way to the greeting screen. It replaces the login
/// screen, so it has no way back.
class HomePage extends StatelessWidget {
  const HomePage({required this.username, required this.title, super.key});

  final String username;

  /// The title of the greeting screen it opens.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.spaceLg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Tokens.sizeContent),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HelloCard(message: 'Welcome, $username!'),
                const SizedBox(height: Tokens.spaceLg),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HelloPage(title: title),
                    ),
                  ),
                  child: const Text('Open greeting'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
