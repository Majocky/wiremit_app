import 'package:flutter/material.dart';

import '../tokens.dart';

/// A rectangular framing guide with corner brackets, drawn over [child]
/// (a camera preview, a captured photo or a placeholder).
class WmDocumentFrame extends StatelessWidget {
  const WmDocumentFrame({
    super.key,
    required this.child,
    this.aspectRatio = 1.42,
    this.highlight = false,
    this.semanticLabel = 'Camera preview with a framing guide',
  });

  final Widget child;

  /// Width / height. Passport data pages are roughly 1.42; ID cards 1.586.
  final double aspectRatio;

  /// Brackets turn the primary colour, e.g. after a good capture.
  final bool highlight;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(WmRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: c.surfaceMuted, child: child),
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(WmSpace.md),
                  child: CustomPaint(painter: _CornerPainter(color: highlight ? c.primary : c.textPrimary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
    final len = size.shortestSide * 0.14;
    final w = size.width;
    final h = size.height;
    final path =
        Path()
          ..moveTo(0, len)
          ..lineTo(0, 0)
          ..lineTo(len, 0)
          ..moveTo(w - len, 0)
          ..lineTo(w, 0)
          ..lineTo(w, len)
          ..moveTo(w, h - len)
          ..lineTo(w, h)
          ..lineTo(w - len, h)
          ..moveTo(len, h)
          ..lineTo(0, h)
          ..lineTo(0, h - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}

/// A face oval over the front camera with a progress ring around it.
class WmFaceOval extends StatelessWidget {
  const WmFaceOval({
    super.key,
    required this.child,
    required this.progress,
    this.progressDuration,
    this.tone = WmOvalTone.normal,
  });

  final Widget child;

  /// 0.0 to 1.0.
  final double progress;

  /// How long the ring takes to reach [progress]. Defaults to the motion
  /// token; zero when reduce motion is on.
  final Duration? progressDuration;
  final WmOvalTone tone;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final reduced = WmMotion.reduced(context);
    final duration = reduced ? Duration.zero : (progressDuration ?? WmMotion.normal);
    final ringColor = switch (tone) {
      WmOvalTone.normal => c.primary,
      WmOvalTone.warning => c.warning,
      WmOvalTone.error => c.error,
    };
    return Semantics(
      label: 'Face guide. ${(progress * 100).round()} percent complete',
      image: true,
      child: AspectRatio(
        aspectRatio: 0.78,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: progress.clamp(0.0, 1.0)),
          duration: duration,
          curve: Curves.linear,
          builder:
              (context, value, _) => CustomPaint(
                foregroundPainter: WmOvalProgressPainter(progress: value, track: c.border, fill: ringColor),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: ClipOval(child: ColoredBox(color: c.surfaceMuted, child: child)),
                ),
              ),
        ),
      ),
    );
  }
}

enum WmOvalTone { normal, warning, error }

/// Draws an oval track and a partial ring starting at the top.
class WmOvalProgressPainter extends CustomPainter {
  WmOvalProgressPainter({required this.progress, required this.track, required this.fill, this.strokeWidth = 6});

  final double progress;
  final Color track;
  final Color fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    if (progress <= 0) return;
    // addArc starts at the top (-90°) so the ring fills clockwise from 12 o'clock.
    final path = Path()..addArc(rect, -1.5708, 6.2832);
    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)), paint..color = fill);
  }

  @override
  bool shouldRepaint(WmOvalProgressPainter old) => old.progress != progress || old.track != track || old.fill != fill;
}
