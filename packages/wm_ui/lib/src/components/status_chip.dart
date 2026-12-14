import 'package:flutter/material.dart';

import '../tokens.dart';

/// Pending = warning. Paid or Active = success. Failed = error.
/// Cancelled = neutral (text secondary).
enum ChipTone { warning, success, error, neutral }

/// Outlined pill with a coloured label. The word always carries the
/// meaning too, so colour is never the only signal.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip({super.key, required this.label, required this.tone, this.icon});

  final String label;
  final ChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final color = switch (tone) {
      ChipTone.warning => c.warning,
      ChipTone.success => c.success,
      ChipTone.error => c.error,
      ChipTone.neutral => c.textSecondary,
    };
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: WmSpace.md, vertical: 2),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(WmRadius.pill), border: Border.all(color: color)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: WmSpace.xs)],
            Flexible(child: Text(label, style: WmText.caption.copyWith(color: color, fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
  }
}
