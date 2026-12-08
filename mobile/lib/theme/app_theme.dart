import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// The app's theme for one brightness, built only from the design tokens: change `.ai/design/tokens.json` and run
/// `./scripts/sdlc design sync` to restyle the app, never a colour or a size here.
ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark ? Tokens.dark : Tokens.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: brightness,
      ).copyWith(
        primary: colors.accent,
        error: colors.danger,
        surface: colors.card,
        onSurface: colors.fg,
        onSurfaceVariant: colors.muted,
        outline: colors.border,
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bg,
    cardTheme: CardThemeData(
      color: colors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusLg),
        side: BorderSide(color: colors.border),
      ),
    ),
    // As in the mockups: a solid accent `+` circle, and outlined buttons (the unselected filters) outlined in accent.
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: const CircleBorder(),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(side: BorderSide(color: scheme.primary)),
    ),
  );
}
