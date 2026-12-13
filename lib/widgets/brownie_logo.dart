import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Set this to 'assets/logo.png' after you add your own logo file
/// to the assets folder and declare it in pubspec.yaml.
const String kLogoAsset = '';

class BrownieLogo extends StatelessWidget {
  const BrownieLogo({
    super.key,
    this.size = 64,
    this.steam = true,
    this.glow = true,
  });

  final double size;
  final bool steam;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: kLogoAsset.isEmpty
          ? _PaintedMark(steam: steam, glow: glow)
          : Image.asset(kLogoAsset, fit: BoxFit.contain),
    );
  }
}

class _PaintedMark extends StatefulWidget {
  const _PaintedMark({required this.steam, required this.glow});

  final bool steam;
  final bool glow;

  @override
  State<_PaintedMark> createState() => _PaintedMarkState();
}

class _PaintedMarkState extends State<_PaintedMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? child) {
        return CustomPaint(
          painter: _MarkPainter(
            t: _c.value,
            steam: widget.steam,
            glow: widget.glow,
          ),
        );
      },
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.t, required this.steam, required this.glow});

  final double t;
  final bool steam;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100.0;
    canvas.save();
    canvas.scale(s);

    if (glow) {
      final Rect glowRect =
          Rect.fromCircle(center: const Offset(50, 58), radius: 52);
      final Paint glowPaint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Palette.caramel.withOpacity(0.32),
            Palette.caramel.withOpacity(0.0),
          ],
        ).createShader(glowRect);
      canvas.drawCircle(const Offset(50, 58), 52, glowPaint);
    }

    if (steam) {
      for (int i = 0; i < 3; i++) {
        final double phase = (t + i / 3.0) % 1.0;
        final double x = 36.0 + i * 14 + math.sin(phase * math.pi * 2) * 2.4;
        final double y = 26.0 - phase * 12;
        final Paint p = Paint()
          ..color = Palette.gold.withOpacity(0.55 * (1 - phase))
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(x, y), Offset(x + 1.5, y - 6.5), p);
      }
    }

    final RRect body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 28, 64, 64),
      const Radius.circular(19),
    );
    final Paint bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF95603A),
          Color(0xFF4C2C19),
          Color(0xFF21120A),
        ],
      ).createShader(body.outerRect);
    canvas.drawRRect(body, bodyPaint);

    final RRect topLayer = RRect.fromRectAndCorners(
      const Rect.fromLTWH(18, 28, 64, 20),
      topLeft: const Radius.circular(19),
      topRight: const Radius.circular(19),
    );
    final Paint topPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFFB77C48), Color(0xFF3B2113)],
      ).createShader(topLayer.outerRect);
    canvas.drawRRect(topLayer, topPaint);

    final Path drizzle = Path()
      ..moveTo(24, 40)
      ..cubicTo(34, 46, 44, 36, 54, 41)
      ..cubicTo(63, 45, 70, 38, 76, 41);
    canvas.drawPath(
      drizzle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: <Color>[Palette.gold, Palette.caramel],
        ).createShader(const Rect.fromLTWH(20, 30, 60, 20)),
    );

    final Paint crumb = Paint()..color = Palette.gold.withOpacity(0.90);
    canvas.drawCircle(const Offset(31, 62), 2.4, crumb);
    canvas.drawCircle(
        const Offset(45, 72), 1.9, crumb..color = Palette.gold.withOpacity(0.65));
    canvas.drawCircle(
        const Offset(63, 60), 2.6, crumb..color = Palette.gold.withOpacity(0.85));
    canvas.drawCircle(
        const Offset(52, 55), 1.4, crumb..color = Palette.gold.withOpacity(0.50));

    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Palette.cream.withOpacity(0.22),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.steam != steam ||
      oldDelegate.glow != glow;
}
