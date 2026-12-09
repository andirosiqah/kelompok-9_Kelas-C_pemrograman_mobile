import 'package:flutter/material.dart';

class PawBackground extends StatelessWidget {
  final Widget child;

  const PawBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: _PawPainter()),
        ),
        child,
      ],
    );
  }
}

class _PawPainter extends CustomPainter {
  const _PawPainter();

  // x (0-1), y (0-1), ukuran, rotasi
  static const List<List<double>> _paws = [
    [0.10, 0.08, 16, -0.4],
    [0.88, 0.16, 20, 0.5],
    [0.18, 0.34, 14, 0.3],
    [0.92, 0.44, 16, -0.3],
    [0.08, 0.58, 20, -0.5],
    [0.86, 0.72, 14, 0.4],
    [0.20, 0.86, 18, 0.2],
    [0.78, 0.94, 16, -0.6],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x0DFFFFFF);
    for (final p in _paws) {
      _drawPaw(
        canvas,
        Offset(size.width * p[0], size.height * p[1]),
        p[2],
        p[3],
        paint,
      );
    }
  }

  void _drawPaw(Canvas canvas, Offset center, double s, double angle, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, s * 0.25), width: s, height: s * 0.8),
      paint,
    );
    final toes = [
      Offset(-s * 0.55, -s * 0.2),
      Offset(-s * 0.2, -s * 0.55),
      Offset(s * 0.2, -s * 0.55),
      Offset(s * 0.55, -s * 0.2),
    ];
    for (final t in toes) {
      canvas.drawOval(
        Rect.fromCenter(center: t, width: s * 0.34, height: s * 0.44),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}