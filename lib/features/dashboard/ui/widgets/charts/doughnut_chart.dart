import 'dart:math' as math;

import 'package:flutter/material.dart';

class DoughnutChart extends StatelessWidget {
  const DoughnutChart({
    super.key,
    required this.progress,
    required this.color,
    this.size = 88,
    this.child,
  });

  final double progress;
  final Color color;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DoughnutPainter(
          progress: progress.clamp(0, 1),
          color: color,
          trackColor: color.withValues(alpha: 0.15),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _DoughnutPainter extends CustomPainter {
  _DoughnutPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final stroke = size.shortestSide * 0.14;
    final rect = Rect.fromCircle(center: center, radius: radius - stroke / 2);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DoughnutPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
