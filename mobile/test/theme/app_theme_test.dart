import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/theme/app_theme.dart';
import 'package:hello_scaffold/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (brightness, colors) in [
    (Brightness.light, Tokens.light),
    (Brightness.dark, Tokens.dark),
  ]) {
    group('${brightness.name} theme', () {
      final theme = buildTheme(brightness);

      test('the floating + button is a filled accent circle', () {
        final fab = theme.floatingActionButtonTheme;
        expect(fab.backgroundColor, colors.accent);
        expect(fab.foregroundColor, theme.colorScheme.onPrimary);
        expect(fab.shape, isA<CircleBorder>());
      });

      test('outlined buttons have an accent outline', () {
        final side = theme.outlinedButtonTheme.style?.side?.resolve({});
        expect(side?.color, colors.accent);
      });
    });
  }
}
