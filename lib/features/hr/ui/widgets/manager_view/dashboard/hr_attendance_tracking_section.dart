import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_tracking_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_chart.dart';

class HrAttendanceTrackingSection extends StatelessWidget {
  const HrAttendanceTrackingSection({
    super.key,
    this.points = const [],
  });

  final List<AttendanceTrackingPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HrAttendanceLegend(scheme: scheme),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: points.isEmpty
              ? Center(
                  child: Text(
                    'No attendance data',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              : HrAttendanceChart(
                  scheme: scheme,
                  points: points,
                ),
        ),
      ],
    );
  }
}
