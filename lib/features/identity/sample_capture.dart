import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Draws a clearly fake "SAMPLE" image, used when there is no camera
/// (simulators). It goes through the same encrypt / review / delete path as
/// a real capture, so the whole flow can be completed.
Future<Uint8List> renderSampleCapture({required bool selfie}) async {
  final width = selfie ? 480.0 : 710.0;
  final height = selfie ? 600.0 : 500.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, width, height);

  canvas.drawRect(rect, Paint()..color = const Color(0xFFDDE5E0));
  final ink = Paint()..color = const Color(0xFF5A645E);

  if (selfie) {
    canvas.drawCircle(Offset(width / 2, height * 0.38), width * 0.2, ink);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(width / 2, height * 0.95), width: width * 0.8, height: height * 0.6),
      ink,
    );
  } else {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(40, 60, width * 0.3, height * 0.6), const Radius.circular(12)),
      ink,
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(width * 0.4, 80.0 + i * 60, width * (0.5 - i * 0.04), 22),
          const Radius.circular(6),
        ),
        ink,
      );
    }
  }

  final label = TextPainter(
    text: const TextSpan(
      text: 'SAMPLE',
      style: TextStyle(color: Color(0xFFB3261E), fontSize: 56, fontWeight: FontWeight.w700),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  label.paint(canvas, Offset((width - label.width) / 2, height - label.height - 24));

  final image = await recorder.endRecording().toImage(width.toInt(), height.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}
