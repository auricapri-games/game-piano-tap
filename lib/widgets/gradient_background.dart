import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Cosmic vertical gradient + faint star vignette used as a Scaffold body
/// across every screen. Kept under 100 lines per the architecture rules.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    required this.child,
    super.key,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            AppColors.backgroundAlt,
            AppColors.background,
          ],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: _StarField()),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: padding ?? EdgeInsets.zero,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StarPainter());
  }
}

class _StarPainter extends CustomPainter {
  static const _stars = <Offset>[
    Offset(0.07, 0.12),
    Offset(0.18, 0.22),
    Offset(0.32, 0.05),
    Offset(0.49, 0.18),
    Offset(0.66, 0.07),
    Offset(0.81, 0.20),
    Offset(0.92, 0.32),
    Offset(0.12, 0.45),
    Offset(0.27, 0.62),
    Offset(0.41, 0.74),
    Offset(0.58, 0.55),
    Offset(0.74, 0.69),
    Offset(0.86, 0.84),
    Offset(0.05, 0.88),
    Offset(0.36, 0.92),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.accent.withValues(alpha: 0.55);
    for (final s in _stars) {
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        1.4,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => false;
}
