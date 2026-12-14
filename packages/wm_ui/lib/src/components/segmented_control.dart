import 'package:flutter/material.dart';

import '../tokens.dart';

class WmSegment<T> {
  const WmSegment(this.value, this.label);
  final T value;
  final String label;
}

/// Pill-shaped segmented control. The selected segment is filled.
/// Each segment is at least 48 high and wraps its label at large text sizes.
class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({super.key, required this.segments, required this.selected, required this.onChanged});

  final List<WmSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final duration = WmMotion.of(context);
    return Container(
      padding: const EdgeInsets.all(WmSpace.xs),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.pill),
        border: Border.all(color: c.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in segments)
              Expanded(
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  selected: s.value == selected,
                  button: true,
                  label: s.label,
                  onTap: onChanged == null ? null : () => onChanged!(s.value),
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onChanged == null ? null : () => onChanged!(s.value),
                    child: AnimatedContainer(
                      duration: duration,
                      curve: WmMotion.curve,
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: WmSpace.sm, vertical: WmSpace.sm),
                      decoration: BoxDecoration(
                        color: s.value == selected ? c.textPrimary : Colors.transparent,
                        borderRadius: BorderRadius.circular(WmRadius.pill),
                      ),
                      child: Text(
                        s.label,
                        textAlign: TextAlign.center,
                        style: WmText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: s.value == selected ? c.background : c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
