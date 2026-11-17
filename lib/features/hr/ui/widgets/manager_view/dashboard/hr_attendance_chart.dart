import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_tracking_model.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrAttendanceLegend extends StatelessWidget {
  const HrAttendanceLegend({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        item(AppColors.accentGreen, l10n.hrDashboardLegendAttendance),
        item(AppColors.danger, l10n.hrDashboardLegendAbsence),
        item(AppColors.secondary, l10n.hrDashboardLegendRequired),
      ],
    );
  }
}

class HrAttendanceChart extends StatelessWidget {
  const HrAttendanceChart({
    super.key,
    required this.scheme,
    required this.points,
  });

  final ColorScheme scheme;
  final List<AttendanceTrackingPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox.expand();
    }

    return CustomPaint(
      painter: HrAttendancePainter(scheme: scheme, points: points),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final point in points)
                Text(
                  point.dayLabel.mock(context),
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
  HrAttendancePainter({required this.scheme, required this.points});

  final ColorScheme scheme;
  final List<AttendanceTrackingPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartH = size.height - 22;
    final gridPaint = Paint()
      ..color = scheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = chartH * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    var maxValue = 1;
    for (final point in points) {
      if (point.requiredCount > maxValue) maxValue = point.requiredCount;
      if (point.attendance > maxValue) maxValue = point.attendance;
      if (point.absence > maxValue) maxValue = point.absence;
    }

    List<double> normalize(int Function(AttendanceTrackingPoint p) pick) {
      return [
        for (final point in points) 1.0 - (pick(point) / maxValue),
      ];
    }

    void drawLine(List<double> values, Color color, {bool dashed = false}) {
      if (values.length < 2) return;
      final path = Path();
      for (var i = 0; i < values.length; i++) {
        final x = size.width * i / (values.length - 1);
        final y = chartH * values[i];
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
        for (var i = 0; i < values.length; i++) {
          final x = size.width * i / (values.length - 1);
          final y = chartH * values[i];
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = color);
        }
      }
    }

    drawLine(
      normalize((p) => p.requiredCount),
      AppColors.secondary,
      dashed: true,
    );
    drawLine(normalize((p) => p.absence), AppColors.danger);
    drawLine(normalize((p) => p.attendance), AppColors.accentGreen);
  }

  @override
  bool shouldRepaint(covariant HrAttendancePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.scheme != scheme;
  }
}
