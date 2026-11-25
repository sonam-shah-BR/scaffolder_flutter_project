// GENERATED from .ai/design/tokens.json by `./scripts/sdlc design sync`.
// Do not edit: change the tokens, then sync. Not formatted on purpose (the formatter skips what is between the markers).
// dart format off
import 'dart:ui' show Color, FontWeight;

/// The colours of one theme.
class TokenColors {
  const TokenColors({
    required this.accent,
    required this.bg,
    required this.border,
    required this.card,
    required this.danger,
    required this.fg,
    required this.muted,
  });

  final Color accent;
  final Color bg;
  final Color border;
  final Color card;
  final Color danger;
  final Color fg;
  final Color muted;
}

/// Every design token the app can use, by name.
abstract final class Tokens {
  static const TokenColors light = TokenColors(
    accent: Color(0xFF4F46E5),
    bg: Color(0xFFFAFAFA),
    border: Color(0xFFE4E4E7),
    card: Color(0xFFFFFFFF),
    danger: Color(0xFFB91C1C),
    fg: Color(0xFF18181B),
    muted: Color(0xFF71717A),
  );

  static const TokenColors dark = TokenColors(
    accent: Color(0xFF818CF8),
    bg: Color(0xFF09090B),
    border: Color(0xFF27272A),
    card: Color(0xFF18181B),
    danger: Color(0xFFF87171),
    fg: Color(0xFFFAFAFA),
    muted: Color(0xFFA1A1AA),
  );

  static const double fontSizeBase = 16;
  static const double fontSizeSm = 12.8;
  static const double fontSizeXl = 32;
  static const double radiusLg = 12;
  static const double radiusMd = 8;
  static const double radiusSm = 6;
  static const double sizeContent = 512;
  static const double spaceLg = 24;
  static const double spaceMd = 16;
  static const double spaceSm = 8;
  static const double spaceXl = 32;
  static const double spaceXs = 4;

  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightSemibold = FontWeight.w600;
}
// dart format on
