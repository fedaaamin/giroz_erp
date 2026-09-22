import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

class HrAttendanceLegend extends StatelessWidget {
  const HrAttendanceLegend({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              t,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );

    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(AppColors.accentGreen, hrDashboardText(context, '(Attendance)')),
        item(AppColors.danger, hrDashboardText(context, '(Absence)')),
        item(AppColors.secondary, hrDashboardText(context, '(Required)')),
      ],
    );
  }
}

class HrAttendanceChart extends StatelessWidget {
  const HrAttendanceChart({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: HrAttendancePainter(scheme: scheme),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final d in const [
                'DAY 1',
                'DAY 5',
                'DAY 10',
                'DAY 15',
                'DAY 20',
              ])
                Text(
                  hrDashboardText(context, d),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class HrAttendancePainter extends CustomPainter {
  HrAttendancePainter({required this.scheme});

  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final chartH = size.height - 22;
    final gridPaint = Paint()
      ..color = scheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = chartH * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    void drawLine(List<double> pts, Color color, {bool dashed = false}) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final x = size.width * i / (pts.length - 1);
        final y = chartH * pts[i];
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = dashed ? 1.5 : 2.4
          ..style = PaintingStyle.stroke,
      );
      if (!dashed) {
        for (var i = 0; i < pts.length; i++) {
          final x = size.width * i / (pts.length - 1);
          final y = chartH * pts[i];
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = color);
        }
      }
    }

    drawLine(
      const [0.225, 0.225, 0.225, 0.225, 0.225],
      AppColors.secondary,
      dashed: true,
    );
    drawLine(const [0.875, 0.90, 0.80, 0.875, 0.975], AppColors.danger);
    drawLine(const [0.325, 0.375, 0.275, 0.375, 0.25], AppColors.accentGreen);
  }

  @override
  bool shouldRepaint(covariant HrAttendancePainter oldDelegate) => false;
}
