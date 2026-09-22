import 'package:flutter/material.dart';

class CampaignBarChartPainter extends CustomPainter {
  const CampaignBarChartPainter({
    required this.values,
    required this.colors,
    required this.gridColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var i = 0; i < 5; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const maxV = 100.0;
    final count = values.length;
    final slot = size.width / count;
    final barWidth = slot * 0.42;

    for (var i = 0; i < count; i++) {
      final h = ((values[i] / maxV).clamp(0.0, 1.0)) * size.height;
      final x = slot * i + (slot - barWidth) / 2;
      final rect = Rect.fromLTWH(x, size.height - h, barWidth, h);
      canvas.drawRect(
        rect,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(covariant CampaignBarChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.colors != colors ||
        oldDelegate.gridColor != gridColor;
  }
}
