import 'package:flutter/material.dart';

import '../tokens.dart';

/// Shows a money amount in the Display style with tabular figures.
/// When [hidden] is true the digits are replaced with dots, and screen
/// readers hear "hidden" instead of the amount.
class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.currency,
    required this.amount,
    this.hidden = false,
    this.label = 'Balance',
    this.style = WmText.display,
  });

  /// e.g. "USD".
  final String currency;

  /// Already formatted, e.g. "1,240.50".
  final String amount;
  final bool hidden;

  /// What the amount is, for screen readers.
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final text = hidden ? '$currency ••••••' : '$currency $amount';
    return Semantics(
      label: hidden ? '$label hidden' : '$label $currency $amount',
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: WmMotion.of(context),
        switchInCurve: WmMotion.curve,
        switchOutCurve: WmMotion.curve,
        layoutBuilder:
            (current, previous) =>
                Stack(alignment: Alignment.centerLeft, children: [...previous, if (current != null) current]),
        child: Text(text, key: ValueKey(hidden), style: style.copyWith(color: c.textPrimary)),
      ),
    );
  }
}
