import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/tasknest_fake.dart';

// FEAT-001's kept criteria (AC-008, AC-009), on the Login screen as FEAT-002 rebuilt it. FEAT-001's other criteria are
// retired: FEAT-002 replaces them (see .ai/specs/FEAT-001-login-page/prd.md).

Future<void> _open(WidgetTester tester) =>
    startApp(tester, buildSession(FakeTaskNest(), MemoryTokenStore()));

bool _passwordHidden(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(of: passwordField, matching: find.byType(EditableText)),
    )
    .obscureText;

void main() {
  testWidgets('AC-008: the password can be shown and hidden', (tester) async {
    await _open(tester);

    expect(_passwordHidden(tester), isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(_passwordHidden(tester), isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(_passwordHidden(tester), isTrue);
  });

  testWidgets('AC-009: forgot password says reset is not available', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(find.text('Forgot password?'));
    await tester.pump();

    expect(find.text('Password reset is not available yet.'), findsOneWidget);
    expect(signInButton, findsOneWidget);
  });
}
