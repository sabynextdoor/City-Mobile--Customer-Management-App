import 'package:flutter/material.dart';
import 'city_mark_painter.dart';

/// Display widget for the City Mobile symbol mark.
class CityMark extends StatelessWidget {
  const CityMark({
    super.key,
    this.size = 64,
    this.color = const Color(0xFFFFFFFF),
    this.gradient,
    this.glow = 0.0,
  });

  final double size;
  final Color color;
  final Gradient? gradient;
  final double glow;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: CityMarkPainter(color: color, gradient: gradient, glow: glow),
    );
  }
}

/// Rounded-square "app icon / badge" version of the mark on a gradient tile.
class CityBadge extends StatelessWidget {
  const CityBadge({
    super.key,
    this.size = 72,
    this.radius = 20,
    this.background,
    this.glow = 0.0,
    this.showBorder = true,
  });

  final double size;
  final double radius;
  final Gradient? background;
  final double glow;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: background ??
            (isDark
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF312E81), Color(0xFF5B21B6)],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  )),
        borderRadius: BorderRadius.circular(radius),
        border: showBorder
            ? Border.all(color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.0), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withValues(alpha: glow > 0 ? 0.35 : 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: CityMark(size: size * 0.56, glow: glow),
      ),
    );
  }
}
