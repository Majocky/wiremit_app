import 'package:flutter/material.dart';

import '../tokens.dart';

/// A placeholder block that gently pulses while content loads.
/// It stays still when reduce motion is on.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({super.key, this.width = double.infinity, required this.height, this.radius = WmRadius.card});

  final double width;
  final double height;
  final double radius;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WmMotion.reduced(context)) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _pulse,
        builder:
            (context, _) => Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: Color.lerp(c.surfaceMuted, c.border, _pulse.value),
                borderRadius: BorderRadius.circular(widget.radius),
              ),
            ),
      ),
    );
  }
}
