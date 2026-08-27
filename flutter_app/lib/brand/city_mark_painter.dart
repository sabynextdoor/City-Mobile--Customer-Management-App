import 'package:flutter/material.dart';

/// City Mobile — symbol-only brand mark.
///
/// An abstract "Pulse Skyline" emblem: three ascending tapered towers
/// (subtle city energy + mobile signal) over a smooth energy/pulse wave
/// that traces the complete service flow (received → repaired → delivered).
/// No letters, no text, no monogram — pure geometric icon.
class CityMarkPainter extends CustomPainter {
  const CityMarkPainter({
    this.color = const Color(0xFFFFFFFF),
    this.gradient,
    this.glow = 0.0,
  });

  final Color color;
  final Gradient? gradient;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final base = h * 0.78;
    final paint = Paint()
      ..isAntiAlias = true;

    // Soft outer glow ring (optional, for splash/app icon)
    if (glow > 0) {
      final glowPaint = Paint()
        ..isAntiAlias = true
        ..shader = RadialGradient(
          center: const Alignment(0, -0.3),
          radius: 1.1,
          colors: [
            color.withValues(alpha: 0.28 * glow),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.42), radius: w * 0.55));
      canvas.drawCircle(Offset(cx, h * 0.42), w * 0.55, glowPaint);
    }

    final g = gradient ?? LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [color.withValues(alpha: 0.95), color.withValues(alpha: 0.7)],
    );
    paint.shader = g.createShader(Rect.fromLTWH(0, 0, w, h));

    // Tower widths
    final leftW = w * 0.13;
    final midW = w * 0.19;
    final rightW = w * 0.12;

    // Tower heights (create an elegant rising skyline)
    final leftTop = h * 0.52;
    final midTop = h * 0.28;
    final rightTop = h * 0.40;

    final leftX = cx - midW / 2 - w * 0.22;
    final midX = cx;
    final rightX = cx + midW / 2 + w * 0.20;

    // Rounded-cap tower path helper
    Path tower(double x, double tw, double top) {
      final hw = tw / 2;
      final r = hw;
      final path = Path()
        ..moveTo(x - hw, base);
      // rounded top cap
      if (top + hw < base) {
        path
          ..lineTo(x - hw, top + hw)
          ..arcToPoint(Offset(x + hw, top + hw), radius: Radius.circular(r), clockwise: false)
          ..lineTo(x + hw, base);
      } else {
        path..lineTo(x + hw, base);
      }
      path.close();
      return path;
    }

    canvas.drawPath(tower(leftX, leftW, leftTop), paint);
    canvas.drawPath(tower(midX, midW, midTop), paint);
    canvas.drawPath(tower(rightX, rightW, rightTop), paint);

    // Energy / service-flow wave sweeping across the base
    final wavePaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    wavePaint.shader = g.createShader(Rect.fromLTWH(0, 0, w, h));

    final wave = Path();
    final startX = w * 0.10;
    final endX = w * 0.90;
    final waveY = h * 0.62;
    final amp = h * 0.05;
    final steps = 5;
    wave.moveTo(startX, waveY);
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = startX + (endX - startX) * t;
      final y = waveY + (i.isOdd ? -amp : 0);
      wave.lineTo(x, y);
    }
    canvas.drawPath(wave, wavePaint);

    // Leading dot (power / recharge node)
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(Offset(endX - w * 0.015, waveY - amp - h * 0.02), w * 0.035, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CityMarkPainter old) =>
      old.color != color || old.gradient != gradient || old.glow != glow;
}
