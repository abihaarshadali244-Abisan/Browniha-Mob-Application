import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Small Pakistan flag drawn with a painter, so it looks the same on
/// every device (no emoji font needed).
class PakistanFlag extends StatelessWidget {
  const PakistanFlag({super.key, this.width = 22});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2.5),
      child: SizedBox(
        width: width,
        height: width * 0.68,
        child: CustomPaint(painter: _FlagPainter()),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint green = Paint()..color = const Color(0xFF1E7A46);
    final Paint white = Paint()..color = Colors.white;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), green);
    canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.25, h), white);

    final Offset center = Offset(w * 0.615, h * 0.5);
    canvas.drawCircle(center, h * 0.26, white);
    canvas.drawCircle(
      Offset(center.dx + h * 0.10, center.dy - h * 0.04),
      h * 0.22,
      green,
    );

    final Path star = Path();
    final Offset starCenter = Offset(w * 0.705, h * 0.33);
    final double outer = h * 0.095;
    for (int i = 0; i < 10; i++) {
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final double radius = i.isEven ? outer : outer * 0.42;
      final Offset point = Offset(
        starCenter.dx + radius * math.cos(angle),
        starCenter.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
