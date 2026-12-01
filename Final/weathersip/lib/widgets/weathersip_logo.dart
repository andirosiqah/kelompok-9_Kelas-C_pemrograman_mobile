
import 'package:flutter/material.dart';

class WeatherSipLogo extends StatelessWidget {
  final double size;

  const WeatherSipLogo({
    super.key,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WeatherSipLogoPainter(),
      ),
    );
  }
}

class _WeatherSipLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 150;

    // SUN BACKGROUND
    final sunPaint = Paint()
      ..color = const Color(0xFFFFF0BE)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 75 * scale, sunPaint);

    // SUN RAYS
    final rayPaint = Paint()
      ..color = const Color(0xFFF4BD43)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 3.141592653589793 / 4);

      final ray = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -54 * scale),
          width: 10 * scale,
          height: 23 * scale,
        ),
        Radius.circular(5 * scale),
      );

      canvas.drawRRect(ray, rayPaint);
      canvas.restore();
    }

    // WATER DROP
    final dropPath = Path()
      ..moveTo(center.dx, center.dy - 32 * scale)
      ..cubicTo(
        center.dx - 7 * scale,
        center.dy - 17 * scale,
        center.dx - 21 * scale,
        center.dy + 2 * scale,
        center.dx - 21 * scale,
        center.dy + 13 * scale,
      )
      ..cubicTo(
        center.dx - 21 * scale,
        center.dy + 27 * scale,
        center.dx - 12 * scale,
        center.dy + 36 * scale,
        center.dx,
        center.dy + 36 * scale,
      )
      ..cubicTo(
        center.dx + 12 * scale,
        center.dy + 36 * scale,
        center.dx + 21 * scale,
        center.dy + 27 * scale,
        center.dx + 21 * scale,
        center.dy + 13 * scale,
      )
      ..cubicTo(
        center.dx + 21 * scale,
        center.dy + 2 * scale,
        center.dx + 7 * scale,
        center.dy - 17 * scale,
        center.dx,
        center.dy - 32 * scale,
      )
      ..close();

    final dropPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF35B8E8),
          Color(0xFF168FC5),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 40 * scale,
        ),
      );

    canvas.drawPath(dropPath, dropPaint);

    // WATER HIGHLIGHT
    final highlightPaint = Paint()
      ..color = const Color(0xFFBDEEFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round;

    final highlightPath = Path()
      ..moveTo(
        center.dx - 13 * scale,
        center.dy + 14 * scale,
      )
      ..cubicTo(
        center.dx - 12 * scale,
        center.dy + 23 * scale,
        center.dx - 5 * scale,
        center.dy + 28 * scale,
        center.dx + 2 * scale,
        center.dy + 29 * scale,
      );

    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
