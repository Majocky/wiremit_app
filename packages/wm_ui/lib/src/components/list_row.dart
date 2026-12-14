import 'package:flutter/material.dart';

import '../tokens.dart';

/// Initials in a circle.
class WmAvatar extends StatelessWidget {
  const WmAvatar({super.key, required this.initials, this.size = WmSize.avatar});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.surfaceMuted, shape: BoxShape.circle),
        child: Text(
          initials,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: WmText.caption.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// A list row: avatar, title and subtitle on the left, an amount and a
/// status chip on the right. At very large text sizes the right side moves
/// under the title so nothing is squeezed or clipped.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailingText,
    this.trailingChip,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final String? trailingText;
  final Widget? trailingChip;
  final VoidCallback? onTap;

  /// One sentence for screen readers, read instead of the separate parts.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: WmText.body.copyWith(fontWeight: FontWeight.w500)),
        Text(subtitle, style: WmText.caption.copyWith(color: c.textSecondary)),
      ],
    );

    final trailing = Column(
      crossAxisAlignment: large ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailingText != null) Text(trailingText!, style: WmText.amount.copyWith(color: c.textPrimary)),
        if (trailingChip != null) ...[const SizedBox(height: WmSpace.xs), trailingChip!],
      ],
    );

    final content =
        large
            ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: WmSpace.md)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [titles, const SizedBox(height: WmSpace.xs), trailing],
                  ),
                ),
              ],
            )
            : LayoutBuilder(
              builder:
                  (context, constraints) => Row(
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: WmSpace.md)],
                      Expanded(child: titles),
                      const SizedBox(width: WmSpace.sm),
                      // Natural width, capped at 60% of the row.
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
                        child: trailing,
                      ),
                    ],
                  ),
            );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      onTap: semanticLabel != null ? onTap : null,
      excludeSemantics: semanticLabel != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WmRadius.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: WmSpace.md), child: content),
        ),
      ),
    );
  }
}

/// Label on the left, switch on the right. The whole row is the target.
class WmSwitchRow extends StatelessWidget {
  const WmSwitchRow({super.key, required this.label, required this.value, required this.onChanged, this.description});

  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WmSize.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: WmSpace.xs),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: WmText.body),
                      if (description != null)
                        Text(description!, style: WmText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: WmSpace.md),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Checkbox with wrapping text; the whole row toggles it.
class WmCheckboxRow extends StatelessWidget {
  const WmCheckboxRow({super.key, required this.value, required this.onChanged, required this.child});

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Usually a Text; may contain a link button next to it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(WmRadius.input),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WmSize.touch),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
              const SizedBox(width: WmSpace.xs),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
