import 'package:flutter/material.dart';

import '../tokens.dart';
import 'status_chip.dart';

/// The pattern for outcome screens (Card added, Submitted, Liveness failed,
/// wallet failure): a toned icon badge, a title, a message and optional
/// extra content. Actions sit outside, pinned to the bottom of the screen.
class WmResultView extends StatelessWidget {
  const WmResultView({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    this.children = const [],
  });

  final IconData icon;
  final ChipTone tone;
  final String title;
  final String message;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final color = switch (tone) {
      ChipTone.success => c.success,
      ChipTone.warning => c.warning,
      ChipTone.error => c.error,
      ChipTone.neutral => c.textSecondary,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Badge(icon: icon, color: color),
        const SizedBox(height: WmSpace.xl),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(title, style: WmText.title.copyWith(color: c.textPrimary)),
        ),
        const SizedBox(height: WmSpace.sm),
        Text(message, style: WmText.body.copyWith(color: c.textSecondary)),
        if (children.isNotEmpty) ...[const SizedBox(height: WmSpace.xl), ...children],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reduced = WmMotion.reduced(context);
    final badge = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 32),
    );
    if (reduced) return ExcludeSemantics(child: badge);
    // A single, short scale-in: 200 ms ease-out like every other motion.
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: WmMotion.normal,
        curve: WmMotion.curve,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: badge,
      ),
    );
  }
}

/// A row of an icon and a short line of text, for tips and reassurance.
class WmInfoRow extends StatelessWidget {
  const WmInfoRow({super.key, required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: color ?? c.textSecondary)),
          const SizedBox(width: WmSpace.sm),
          Expanded(child: Text(text, style: WmText.caption.copyWith(color: c.textSecondary))),
        ],
      ),
    );
  }
}

/// A small outlined tip pill ("No glare"); shows a tick when [done].
class WmTipChip extends StatelessWidget {
  const WmTipChip({super.key, required this.label, this.done = false, this.active = false});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final color = done ? c.success : (active ? c.textPrimary : c.textSecondary);
    return Semantics(
      label: done ? '$label, done' : (active ? '$label, current' : label),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: WmSpace.md, vertical: WmSpace.xs),
        decoration: BoxDecoration(
          color: active ? c.surfaceMuted : Colors.transparent,
          borderRadius: BorderRadius.circular(WmRadius.pill),
          border: Border.all(color: done ? c.success : (active ? c.textPrimary : c.border)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[Icon(Icons.check, size: 14, color: color), const SizedBox(width: WmSpace.xs)],
            Flexible(child: Text(label, style: WmText.caption.copyWith(color: color, fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
  }
}
