import 'package:flutter/material.dart';

/// Spacing on the 4 pt grid. Screens use [screen] as their outer padding.
class WmSpace {
  WmSpace._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screen = 20;
}

/// Corner radii. Buttons and chips are pills.
class WmRadius {
  WmRadius._();
  static const double input = 8;
  static const double card = 12;
  static const double pill = 999;
}

/// Fixed sizes from the design language.
class WmSize {
  WmSize._();
  static const double touch = 48;
  static const double button = 52;
  static const double icon = 24;
  static const double avatar = 40;
}

/// Motion: one duration and one curve. [of] returns zero when the
/// system "reduce motion" setting is on.
class WmMotion {
  WmMotion._();
  static const Duration normal = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context) =>
      reduced(context) ? Duration.zero : normal;
}

/// Type scale (Poppins, bundled). Flutter's `height` is a multiplier,
/// so a 40 pt line on 32 pt text is 40 / 32.
class WmText {
  WmText._();
  static const String fontFamily = 'Poppins';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );
  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );
  static const heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );
  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );
  static const button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  /// Body with tabular digits, for amounts in lists.
  static const amount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );
}

/// Semantic colour tokens, attached to [ThemeData] as an extension.
/// Read them with `WmColors.of(context)`.
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.cardArt,
    required this.onCardArt,
  });

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;

  /// Placeholders, skeletons and camera backdrops.
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

  /// The physical card artwork stays dark in both themes.
  final Color cardArt;
  final Color onCardArt;

  // Contrast ratios (WCAG 2.1, checked with WebAIM) are listed in README.md.
  static const light = WmColors(
    primary: Color(0xFF1B7A3D),
    primaryPressed: Color(0xFF145C2E),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF7F8F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF1EF),
    textPrimary: Color(0xFF121614),
    textSecondary: Color(0xFF5A645E),
    border: Color(0xFFD5DAD7),
    success: Color(0xFF1B7A3D),
    warning: Color(0xFF8A5A00),
    error: Color(0xFFB3261E),
    cardArt: Color(0xFF0E2A1A),
    onCardArt: Color(0xFFFFFFFF),
  );

  static const dark = WmColors(
    primary: Color(0xFF4CC97A),
    primaryPressed: Color(0xFF3DAF67),
    onPrimary: Color(0xFF0B1F12),
    background: Color(0xFF0F1412),
    surface: Color(0xFF1A211D),
    surfaceMuted: Color(0xFF232B26),
    textPrimary: Color(0xFFEEF2EF),
    textSecondary: Color(0xFFA9B4AD),
    border: Color(0xFF2E3832),
    success: Color(0xFF5BD68A),
    warning: Color(0xFFF2B544),
    error: Color(0xFFFF8A80),
    cardArt: Color(0xFF0E2A1A),
    onCardArt: Color(0xFFFFFFFF),
  );

  static WmColors of(BuildContext context) =>
      Theme.of(context).extension<WmColors>() ?? light;

  @override
  WmColors copyWith() => this;

  @override
  WmColors lerp(WmColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return WmColors(
      primary: l(primary, other.primary),
      primaryPressed: l(primaryPressed, other.primaryPressed),
      onPrimary: l(onPrimary, other.onPrimary),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      border: l(border, other.border),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      cardArt: l(cardArt, other.cardArt),
      onCardArt: l(onCardArt, other.onCardArt),
    );
  }
}
