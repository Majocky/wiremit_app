import 'package:flutter/material.dart';

import '../tokens.dart';

/// Segmented progress bar with a caption: "Step 1 of 3: Identity document".
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({super.key, required this.current, required this.total, required this.label});

  /// 1-based.
  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final caption = 'Step $current of $total: $label';
    return Semantics(
      label: caption,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current ? c.primary : c.border,
                      borderRadius: BorderRadius.circular(WmRadius.pill),
                    ),
                  ),
                ),
                if (i < total) const SizedBox(width: WmSpace.xs),
              ],
            ],
          ),
          const SizedBox(height: WmSpace.sm),
          Text(caption, style: WmText.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}
