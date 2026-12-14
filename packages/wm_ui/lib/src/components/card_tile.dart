import 'package:flutter/material.dart';

import '../tokens.dart';

/// A bordered surface with the card radius. Used for grouped content.
class WmPanel extends StatelessWidget {
  const WmPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(WmSpace.lg),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(WmRadius.card),
      side: BorderSide(color: c.border),
    );
    return Material(
      color: color ?? c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// A small picture of the physical card.
class WmCardThumbnail extends StatelessWidget {
  const WmCardThumbnail({super.key, this.width = 56});

  final double width;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: width / 1.586,
        decoration: BoxDecoration(
          color: c.cardArt,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: c.border),
        ),
        alignment: Alignment.bottomRight,
        padding: const EdgeInsets.all(4),
        child: Container(
          width: width * 0.22,
          height: 3,
          decoration: BoxDecoration(color: c.onCardArt.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(2)),
        ),
      ),
    );
  }
}

/// Card summary row: thumbnail, name, masked number and a trailing widget
/// (usually a status chip).
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: WmText.body.copyWith(fontWeight: FontWeight.w500)),
        Text(subtitle, style: WmText.caption.copyWith(color: c.textSecondary)),
      ],
    );

    final Widget content =
        large
            ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WmCardThumbnail(),
                const SizedBox(height: WmSpace.sm),
                texts,
                if (trailing != null) ...[const SizedBox(height: WmSpace.sm), trailing!],
              ],
            )
            : LayoutBuilder(
              builder:
                  (context, constraints) => Row(
                    children: [
                      const WmCardThumbnail(),
                      const SizedBox(width: WmSpace.md),
                      Expanded(child: texts),
                      if (trailing != null) ...[
                        const SizedBox(width: WmSpace.sm),
                        // The chip keeps its natural width (one line) but never
                        // takes more than 60% of the row, so it can't overflow.
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
                          child: trailing!,
                        ),
                      ],
                    ],
                  ),
            );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      onTap: semanticLabel != null ? onTap : null,
      excludeSemantics: semanticLabel != null,
      child: WmPanel(
        onTap: onTap,
        padding: const EdgeInsets.all(WmSpace.md),
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: WmSize.touch), child: content),
      ),
    );
  }
}

/// The full card face: brand, masked number, holder and expiry.
class WmCardArt extends StatelessWidget {
  const WmCardArt({
    super.key,
    required this.number,
    required this.holder,
    required this.expiry,
    this.brand = 'VISA',
    this.footer,
  });

  /// Either the masked number or the revealed one.
  final String number;
  final String holder;
  final String expiry;
  final String brand;

  /// Optional extra line under the number (e.g. CVV when revealed).
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final on = c.onCardArt;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = constraints.maxWidth / 1.586;
        return Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.all(WmSpace.lg),
          decoration: BoxDecoration(
            color: c.cardArt,
            borderRadius: BorderRadius.circular(WmRadius.card),
            border: Border.all(color: c.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('wiremit', style: WmText.heading.copyWith(color: on, fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    brand,
                    style: WmText.heading.copyWith(color: on, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: WmSpace.lg),
              Text(
                number,
                style: WmText.heading.copyWith(
                  color: on,
                  letterSpacing: 1.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (footer != null) Text(footer!, style: WmText.caption.copyWith(color: on)),
              const SizedBox(height: WmSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Text(holder, style: WmText.caption.copyWith(color: on))),
                  Text(
                    expiry,
                    style: WmText.caption.copyWith(color: on, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
