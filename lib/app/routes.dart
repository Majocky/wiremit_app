import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Page transition from the motion tokens: 200 ms, ease-out, a short fade
/// and slide. With reduce motion on, pages appear instantly.
Route<T> wmRoute<T>(BuildContext context, Widget page, {String? name}) {
  final reduced = WmMotion.reduced(context);
  final duration = reduced ? Duration.zero : WmMotion.normal;
  return PageRouteBuilder<T>(
    settings: RouteSettings(name: name),
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: WmMotion.curve);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Route names used to pop back to a specific step.
class Routes {
  Routes._();
  static const cardDetails = 'card-details';
  static const identityDocument = 'identity-document';
}
