import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the app theme from one palette. Everything visual reads from
/// [WmColors] and [WmText], so changing a token changes the whole app.
ThemeData buildWmTheme(WmColors c, Brightness brightness) {
  final textTheme = TextTheme(
    displaySmall: WmText.display,
    titleLarge: WmText.title,
    titleMedium: WmText.heading,
    bodyLarge: WmText.body,
    bodyMedium: WmText.body,
    bodySmall: WmText.caption,
    labelLarge: WmText.button,
    labelMedium: WmText.caption,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: WmText.fontFamily,
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    dividerColor: c.border,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
    ),
    textTheme: textTheme,
    iconTheme: IconThemeData(color: c.textPrimary, size: WmSize.icon),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceMuted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.textSecondary,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(color: c.textSecondary, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.selected) ? c.primary : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.onPrimary),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.primary,
      linearTrackColor: c.surfaceMuted,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.textPrimary,
      contentTextStyle: WmText.body.copyWith(color: c.background),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      showDragHandle: true,
      dragHandleColor: c.border,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WmRadius.card),
        ),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.primary),
    extensions: [c],
  );
}
