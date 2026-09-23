import 'package:flutter/material.dart';

class BarChartPainter extends CustomPainter {
  BarChartPainter({
    required this.values,
    required this.colors,
  });

  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxV = values.reduce((a, b) => a > b ? a : b).clamp(1, double.infinity);
    final barWidth = size.width / (values.length * 1.8);
    final gap = barWidth * 0.8;

    for (var i = 0; i < values.length; i++) {
      final h = (values[i] / maxV) * size.height;
      final x = i * (barWidth + gap) + gap / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - h, barWidth, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
