import 'package:flutter/material.dart';

class CatEarsCard extends StatelessWidget {
  final Widget child;
  final Color color;

  const CatEarsCard({
    super.key,
    required this.child,
    this.color = const Color(0xFF5B3A9E),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -22,
            left: 26,
            child: CustomPaint(
              size: const Size(46, 30),
              painter: _EarPainter(color: color, mirrored: false),
            ),
          ),
          Positioned(
            top: -22,
            right: 26,
            child: CustomPaint(
              size: const Size(46, 30),
              painter: _EarPainter(color: color, mirrored: true),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _EarPainter extends CustomPainter {
  final Color color;
  final bool mirrored;

  const _EarPainter({required this.color, required this.mirrored});

  double _x(double x, Size size) => mirrored ? size.width - x : x;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()
      ..moveTo(_x(0, size), size.height)
      ..lineTo(_x(size.width * 0.12, size), 0)
      ..lineTo(_x(size.width, size), size.height)
      ..close();
    canvas.drawPath(outer, Paint()..color = color);

    final inner = Path()
      ..moveTo(_x(size.width * 0.18, size), size.height)
      ..lineTo(_x(size.width * 0.2, size), size.height * 0.3)
      ..lineTo(_x(size.width * 0.7, size), size.height)
      ..close();
    canvas.drawPath(inner, Paint()..color = const Color(0xFFFF8FAB));
  }

  @override
  bool shouldRepaint(covariant _EarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.mirrored != mirrored;
}