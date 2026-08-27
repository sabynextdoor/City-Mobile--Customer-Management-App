import 'package:flutter/material.dart';
import 'dart:async';
import '../theme/app_colors.dart';
import '../brand/city_badge.dart';
import '../motion/motion.dart';

class SplashScreen extends StatefulWidget {
  final Widget child;
  const SplashScreen({super.key, required this.child});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bgFade;
  late final Animation<double> _scale;
  late final Animation<double> _glow;
  late final Animation<double> _sweep;
  late final Animation<double> _contentIn;
  late final Animation<double> _barPulse;
  Timer? _navigateTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );

    _bgFade = CurvedAnimation(parent: _controller, curve: const Interval(0, 0.5, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Motion.fastOut),
    );
    _glow = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.55), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.55, end: 0.85), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _sweep = CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.9, curve: Curves.easeInOut));
    _contentIn = CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.9, curve: Motion.fastOut));
    _barPulse = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
    _navigateTimer = Timer(const Duration(milliseconds: 1850), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.child,
        transitionDuration: const Duration(milliseconds: 480),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final s = _sweep.value;
          final gradAlignX = -1.4 + 2.8 * s;
          return Opacity(
            opacity: _bgFade.value,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.darkBackground, const Color(0xFF0A0E1F), const Color(0xFF100B2E)],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Ambient radial light
                  Center(
                    child: Container(
                      width: 380,
                      height: 380,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.22 * _glow.value),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Shimmer sweep across the whole screen
                  IgnorePointer(
                    child: ShaderMask(
                      shaderCallback: (rect) => LinearGradient(
                        begin: Alignment(-1.5 + gradAlignX, -1),
                        end: Alignment(2.0 - gradAlignX, 1),
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.06),
                          Colors.transparent,
                        ],
                      ).createShader(rect),
                      blendMode: BlendMode.srcATop,
                      child: Container(color: Colors.white),
                    ),
                  ),

                  // Center brand
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _scale,
                          child: CityBadge(
                            size: 96,
                            radius: 26,
                            glow: _glow.value,
                            background: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF312E81), Color(0xFF6D28D9)],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        FadeTransition(
                          opacity: _contentIn,
                          child: Column(children: [
                            const Text(
                              'CITY MOBILE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Premium Mobile Shop Manager',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Elegant pulse bar instead of spinner
                            Container(
                              width: 90,
                              height: 3,
                              margin: const EdgeInsets.symmetric(horizontal: 40),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: 0.4,
                                child: AnimatedBuilder(
                                  animation: _barPulse,
                                  builder: (context, _) => Align(
                                    alignment: Alignment(-2 + 4 * _barPulse.value, 0),
                                    child: Container(
                                      width: 36,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFF818CF8), Color(0xFFA78BFA)],
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
