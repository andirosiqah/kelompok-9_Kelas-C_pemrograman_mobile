
import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedWaterGlass extends StatefulWidget {
  final double progress;

  const AnimatedWaterGlass({
    super.key,
    required this.progress,
  });

  @override
  State<AnimatedWaterGlass> createState() =>
      _AnimatedWaterGlassState();
}

class _AnimatedWaterGlassState extends State<AnimatedWaterGlass>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _splashController;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      );
  }

  @override
  void didUpdateWidget(covariant AnimatedWaterGlass oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.progress != widget.progress) {
      _splashController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();

    _splashController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetProgress = widget.progress.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: targetProgress,
      ),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, animatedProgress, child) {
        return AnimatedBuilder(
          animation: Listenable.merge([
            _waveController,
            _splashController,
          ]),
          builder: (context, child) {
            return CustomPaint(
              size: const Size(110, 150),
              painter: _WaterGlassPainter(
                progress: animatedProgress,
                wavePhase: _waveController.value * 2 * math.pi,
                splashProgress: _splashController.value,
              ),
            );
          },
        );
      },
    );
  }
}

class _WaterGlassPainter extends CustomPainter {
  final double progress;
  final double wavePhase;
  final double splashProgress;

  _WaterGlassPainter({
    required this.progress,
    required this.wavePhase,
    required this.splashProgress,
  });

  
@override
void paint(Canvas canvas, Size size) {
  // Outer glass shape: wider at the top, narrower at the bottom.
  final glassPath = Path()
    ..moveTo(18, 10)
    ..quadraticBezierTo(18, 5, 25, 5)
    ..lineTo(85, 5)
    ..quadraticBezierTo(92, 5, 92, 10)
    ..lineTo(81, 138)
    ..quadraticBezierTo(80, 145, 73, 145)
    ..lineTo(37, 145)
    ..quadraticBezierTo(30, 145, 29, 138)
    ..close();

  // Inner glass shape.
  final innerPath = Path()
    ..moveTo(24, 15)
    ..lineTo(86, 15)
    ..lineTo(77, 135)
    ..quadraticBezierTo(76, 139, 71, 139)
    ..lineTo(39, 139)
    ..quadraticBezierTo(34, 139, 33, 135)
    ..close();

  // Glass background.
  final glassPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.16);

  canvas.drawPath(glassPath, glassPaint);

  // Water inside the glass.
  if (progress > 0) {
    canvas.save();
    canvas.clipPath(innerPath);

    final waterTop = 139 - (124 * progress);

    final waterPath = Path()
      ..moveTo(24, waterTop);

    for (double x = 24; x <= 86; x += 2) {
      final y = waterTop +
          math.sin(x / 12 + wavePhase) * 3;

      waterPath.lineTo(x, y);
    }

    waterPath
      ..lineTo(86, 150)
      ..lineTo(24, 150)
      ..close();

    final waterPaint = Paint()
      ..color = const Color(0xFF69D2F5);

    canvas.drawPath(waterPath, waterPaint);

    // WATER SPLASH EFFECT
if (splashProgress < 0.7 && progress > 0) {
  final splashPhase = splashProgress / 0.7;
  final splashOpacity = 1 - splashPhase;
  final splashHeight = 12 * (1 - splashPhase);

  final splashPaint = Paint()
    ..color = Colors.white.withValues(alpha: splashOpacity)
    ..style = PaintingStyle.fill;

  final centerX = 55.0;
  final waterLevel = waterTop;

  // Left splash
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(
        centerX - 13,
        waterLevel - splashHeight,
      ),
      width: 7,
      height: 12 * (1 - splashProgress),
    ),
    splashPaint,
  );

  // Right splash
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(
        centerX + 13,
        waterLevel - splashHeight * 0.7,
      ),
      width: 7,
      height: 10 * (1 - splashProgress),
    ),
    splashPaint,
  );

  // Center splash
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(
        centerX,
        waterLevel - splashHeight * 1.3,
      ),
      width: 6,
      height: 9 * (1 - splashProgress),
    ),
    splashPaint,
  );
}

    canvas.restore();
  }

  // Glass outline.
  final outlinePaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  canvas.drawPath(glassPath, outlinePaint);

  // Oval glass rim.
  canvas.drawOval(
    Rect.fromLTWH(18, 4, 74, 13),
    outlinePaint,
  );

  // Glass highlights.
  final highlightPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.7)
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;

  canvas.drawLine(
    const Offset(25, 25),
    const Offset(23, 50),
    highlightPaint,
  );

  canvas.drawLine(
    const Offset(22, 57),
    const Offset(22, 63),
    highlightPaint,
  );
}


  @override
  bool shouldRepaint(covariant _WaterGlassPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wavePhase != wavePhase;
  }
}
