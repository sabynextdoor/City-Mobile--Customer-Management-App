import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Calm, premium error state with elegant retry — no harsh messaging.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.message = 'Something went wrong',
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84, height: 84,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.danger.withValues(alpha: isDark ? 0.18 : 0.08),
                    AppColors.info.withValues(alpha: isDark ? 0.12 : 0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded,
                  size: 38, color: AppColors.warning),
            ),
            const SizedBox(height: 20),
            Text('Unable to load', style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w700, color: cs.onSurface,
            ), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(
              fontSize: 13, color: cs.onSurfaceVariant, height: 1.5,
            ), textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 22),
              PressableRetry(onRetry: onRetry!),
            ],
          ],
        ),
      ),
    );
  }
}

class PressableRetry extends StatelessWidget {
  const PressableRetry({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded, size: 18),
      label: const Text('Try Again'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Animated number that counts up on first build — for dashboard stat data.
/// Uses integer counts by default; pass [decimalPlaces] for money values.
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.duration = const Duration(milliseconds: 700),
    this.style,
    this.prefix = '',
    this.decimalPlaces = 0,
  });

  final double value;
  final Duration duration;
  final TextStyle? style;
  final String prefix;
  final int decimalPlaces;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final v = widget.value * _anim.value;
        String text;
        if (widget.decimalPlaces == 0) {
          text = widget.prefix + v.round().toString();
        } else {
          text = widget.prefix + v.toStringAsFixed(widget.decimalPlaces);
        }
        return Text(text,
            style: widget.style ??
                const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary));
      },
    );
  }
}
