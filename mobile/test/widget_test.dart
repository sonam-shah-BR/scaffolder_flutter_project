import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hello_scaffold/app.dart';

void main() {
  testWidgets('starts on the login screen (FEAT-001)', (tester) async {
    await tester.pumpWidget(const HelloApp());

    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    expect(find.text('Hello, World!'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      appTitle,
    );
  });

  testWidgets('has a light and a dark theme', (tester) async {
    await tester.pumpWidget(const HelloApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
  });
}
