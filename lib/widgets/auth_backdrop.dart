import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Warm, moving cocoa background used by the splash, auth and home screens.
class AuthBackdrop extends StatefulWidget {
  const AuthBackdrop({super.key});

  @override
  State<AuthBackdrop> createState() => _AuthBackdropState();
}

class _AuthBackdropState extends State<AuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _glow(double diameter, Color color) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withOpacity(0.0)],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? child) {
        final double t = _c.value;
        final double wave = math.sin(t * math.pi * 2);
        final double wave2 = math.cos(t * math.pi * 2);

        return Stack(
          children: <Widget>[
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Color(0xFF140B06),
                      Color(0xFF0B0603),
                      Color(0xFF1B0E07),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: -140 + wave * 40,
              top: -150 + wave2 * 30,
              child: _glow(560, Palette.caramel.withOpacity(0.18)),
            ),
            Positioned(
              right: -180 - wave * 30,
              bottom: -200 + wave2 * 40,
              child: _glow(640, const Color(0xFF6B3A20).withOpacity(0.30)),
            ),
            Positioned.fill(child: CustomPaint(painter: _CrumbsPainter(t: t))),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.15,
                    colors: <Color>[
                      Colors.transparent,
                      Colors.black.withOpacity(0.55),
                    ],
                    stops: const <double>[0.55, 1.0],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CrumbsPainter extends CustomPainter {
  const _CrumbsPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint();
    for (int i = 0; i < 22; i++) {
      final double seed = (i * 0.137) % 1.0;
      final double progress = (t + seed) % 1.0;
      final double y = size.height * (1.15 - progress * 1.3);
      final double x = size.width * ((i * 0.173) % 1.0) +
          math.sin(progress * math.pi * 4 + i) * 14;
      final double r = 1.0 + (i % 4) * 0.8;
      p.color = Palette.gold
          .withOpacity(0.04 + 0.10 * math.sin(progress * math.pi).abs());
      canvas.drawCircle(Offset(x, y), r, p);
    }
  }

  @override
  bool shouldRepaint(covariant _CrumbsPainter oldDelegate) =>
      oldDelegate.t != t;
}
