import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/app.dart';
import 'package:material_ui/material_ui.dart';

import 'support/tasknest_fake.dart';

void main() {
  testWidgets('starts on the login screen when no token is stored', (
    tester,
  ) async {
    await startApp(tester, buildSession(FakeTaskNest(), MemoryTokenStore()));

    expect(signInButton, findsOneWidget);
    expect(find.text('Hello, World!'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      appTitle,
    );
  });

  testWidgets('shows a loading state while the stored token is read', (
    tester,
  ) async {
    await tester.pumpWidget(
      HelloApp(session: buildSession(FakeTaskNest(), MemoryTokenStore())),
    );

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(signInButton, findsOneWidget);
  });

  testWidgets('has a light and a dark theme', (tester) async {
    await startApp(tester, buildSession(FakeTaskNest(), MemoryTokenStore()));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
  });
}
