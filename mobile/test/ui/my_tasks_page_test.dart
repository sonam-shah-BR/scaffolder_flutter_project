import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/tasknest_fake.dart';

/// Starts the app with a stored token, so it opens on `My tasks`.
Future<MemoryTokenStore> _openSignedIn(WidgetTester tester) async {
  final store = MemoryTokenStore(testToken);
  await startApp(tester, buildSession(FakeTaskNest(), store));
  return store;
}

void _expectAtLeast48(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets);
  for (final element in finder.evaluate()) {
    final size = tester.getSize(find.byElementPredicate((e) => e == element));
    expect(size.width, greaterThanOrEqualTo(48), reason: '$element width');
    expect(size.height, greaterThanOrEqualTo(48), reason: '$element height');
  }
}

void main() {
  testWidgets('AC-014: Back on My tasks after sign-in does not return to '
      'Login', (tester) async {
    await startApp(tester, buildSession(FakeTaskNest(), MemoryTokenStore()));
    await signInThroughForm(tester);

    final popped = await pressBack(tester);

    expect(popped, isFalse);
    expect(myTasksTitle, findsOneWidget);
    expect(signInButton, findsNothing);
  });

  testWidgets('AC-015: Log out from the overflow menu opens Login with empty '
      'fields', (tester) async {
    await _openSignedIn(tester);

    await chooseMenuItem(tester, 'Log out');

    expect(signInButton, findsOneWidget);
    expect(myTasksTitle, findsNothing);
    expect(textIn(tester, emailField), isEmpty);
    expect(textIn(tester, passwordField), isEmpty);
  });

  testWidgets('AC-017: Back after logout does not return to My tasks', (
    tester,
  ) async {
    await _openSignedIn(tester);
    await chooseMenuItem(tester, 'Log out');

    final popped = await pressBack(tester);

    expect(popped, isFalse);
    expect(signInButton, findsOneWidget);
    expect(myTasksTitle, findsNothing);
  });

  testWidgets('AC-018: Open greeting from the overflow menu shows the Hello '
      'screen', (tester) async {
    await _openSignedIn(tester);

    await chooseMenuItem(tester, 'Open greeting');

    expect(find.text('Hello, World!'), findsOneWidget);
  });

  testWidgets('AC-021: every tappable control on Login and My tasks is at '
      'least 48 dp', (tester) async {
    await startApp(tester, buildSession(FakeTaskNest(), MemoryTokenStore()));

    _expectAtLeast48(tester, find.byType(TextField));
    _expectAtLeast48(tester, find.byType(FilledButton));
    _expectAtLeast48(tester, find.byType(TextButton));
    _expectAtLeast48(
      tester,
      find.ancestor(
        of: find.byTooltip('Show password'),
        matching: find.byType(IconButton),
      ),
    );

    await signInThroughForm(tester);

    _expectAtLeast48(
      tester,
      find.ancestor(of: moreOptions, matching: find.byType(IconButton)),
    );
    await tester.tap(moreOptions);
    await tester.pumpAndSettle();
    final menuItems = find.byWidgetPredicate((w) => w is PopupMenuItem);
    expect(menuItems, findsNWidgets(2));
    _expectAtLeast48(tester, menuItems);
  });
}
