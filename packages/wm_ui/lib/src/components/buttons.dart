import 'package:flutter/material.dart';

import '../tokens.dart';

/// Filled pill in the primary colour, 52 high, full width.
/// Pass `onPressed: null` to disable it.
class WmPrimaryButton extends StatelessWidget {
  const WmPrimaryButton({super.key, required this.label, required this.onPressed, this.busy = false});

  final String label;
  final VoidCallback? onPressed;

  /// Shows a small progress indicator and blocks taps while true.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Semantics(
      liveRegion: busy,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(WmSize.touch, WmSize.button)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: WmSpace.xl, vertical: WmSpace.md)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: const WidgetStatePropertyAll(WmText.button),
          elevation: const WidgetStatePropertyAll(0),
          animationDuration: WmMotion.of(context),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return c.surfaceMuted;
            if (s.contains(WidgetState.pressed)) return c.primaryPressed;
            return c.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.textSecondary : c.onPrimary,
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        child:
            busy
                ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: c.textSecondary),
                )
                : Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Outline pill, same size as the primary button.
class WmSecondaryButton extends StatelessWidget {
  const WmSecondaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(WmSize.touch, WmSize.button)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: WmSpace.xl, vertical: WmSpace.md)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: const WidgetStatePropertyAll(WmText.button),
      animationDuration: WmMotion.of(context),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? c.textSecondary : c.textPrimary,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.pressed) ? c.surfaceMuted : Colors.transparent,
      ),
      side: WidgetStateProperty.resolveWith(
        (s) => BorderSide(color: s.contains(WidgetState.disabled) ? c.border : c.textSecondary),
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    );
    final text = Text(label, textAlign: TextAlign.center);
    if (icon == null) {
      return OutlinedButton(onPressed: onPressed, style: style, child: text);
    }
    return OutlinedButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: WmSize.icon), label: text);
  }
}

/// Underlined text action in the primary colour, with a 48 x 48 minimum
/// touch target.
class WmTextButton extends StatelessWidget {
  const WmTextButton({super.key, required this.label, required this.onPressed, this.semanticLabel, this.color});

  final String label;
  final VoidCallback? onPressed;

  /// Longer label for screen readers, e.g. "See all activity" for "See all".
  final String? semanticLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final fg = onPressed == null ? c.textSecondary : (color ?? c.primary);
    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: onPressed != null,
      onTap: semanticLabel != null ? onPressed : null,
      excludeSemantics: semanticLabel != null,
      child: TextButton(
        onPressed: onPressed,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(WmSize.touch, WmSize.touch)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: WmSpace.sm)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          foregroundColor: WidgetStatePropertyAll(fg),
          overlayColor: WidgetStatePropertyAll(c.surfaceMuted),
          textStyle: WidgetStatePropertyAll(
            WmText.button.copyWith(decoration: TextDecoration.underline, decorationColor: fg),
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// A round icon button with a 48 x 48 target and a required label, so
/// screen readers never meet an unlabelled icon.
class WmIconButton extends StatelessWidget {
  const WmIconButton({super.key, required this.icon, required this.label, required this.onPressed, this.color});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      iconSize: WmSize.icon,
      constraints: const BoxConstraints(minWidth: WmSize.touch, minHeight: WmSize.touch),
      color: color ?? c.textPrimary,
      icon: Icon(icon),
    );
  }
}
