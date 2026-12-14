import 'package:flutter/material.dart';

import '../tokens.dart';
import 'buttons.dart';

enum WmTopBarAction { back, close, none }

/// The screen header from the wireframes: an action on the left and the
/// title in the Heading style. Unlike AppBar, the title wraps at large text
/// sizes instead of being cut off.
class WmTopBar extends StatelessWidget {
  const WmTopBar({super.key, required this.title, this.action = WmTopBarAction.back, this.onAction, this.trailing});

  final String title;
  final WmTopBarAction action;

  /// Defaults to popping the current route.
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final tap = onAction ?? () => Navigator.of(context).maybePop();
    final hasBack = action == WmTopBarAction.back;
    final hasClose = action == WmTopBarAction.close;
    // The title starts on the screen gutter unless a back button sits before
    // it, and the bar is always at least one touch target tall, so the title
    // doesn't jump between steps that have a back, close or no button.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        hasBack ? WmSpace.xs : WmSpace.screen,
        WmSpace.xs,
        hasClose || trailing != null ? WmSpace.xs : WmSpace.screen,
        WmSpace.xs,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WmSize.touch),
        child: Row(
          children: [
            if (hasBack) WmIconButton(icon: Icons.arrow_back, label: 'Back', onPressed: tap),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: hasBack ? WmSpace.xs : 0),
                child: Semantics(
                  header: true,
                  child: Text(title, style: WmText.heading.copyWith(color: c.textPrimary)),
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (hasClose) WmIconButton(icon: Icons.close, label: 'Close', onPressed: tap),
          ],
        ),
      ),
    );
  }
}

/// A section heading row with an optional action on the right
/// ("Your card · Manage", "Recent activity · See all").
class WmSectionHeader extends StatelessWidget {
  const WmSectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: WmText.heading.copyWith(color: c.textPrimary))),
        ),
        if (action != null) action!,
      ],
    );
  }
}
