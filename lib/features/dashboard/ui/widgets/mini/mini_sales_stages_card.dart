import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/mini/mini_card_shell.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';

class MiniSalesStagesCard extends StatelessWidget {
  const MiniSalesStagesCard({super.key, this.analytics});

  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rate = analytics?.successRatePercent ?? 82;
    final stages = analytics?.salesStages ??
        const [
          CrmSalesStage(id: 'a', percent: 75, colorValue: 0xFFBA1A1A),
          CrmSalesStage(id: 'b', percent: 62, colorValue: 0xFF0058BE),
          CrmSalesStage(id: 'c', percent: 45, colorValue: 0xFF45464D),
        ];

    return MiniCardShell(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              dashboardWidgetLabel(
                context,
                DashboardWidgetType.salesStagesRadial,
              ),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(88),
                  painter: MiniRingsPainter(stages: stages),
                ),
                Text(
                  '${rate.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MiniRingsPainter extends CustomPainter {
  MiniRingsPainter({required this.stages});

  final List<CrmSalesStage> stages;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final count = stages.length;
    if (count == 0) return;
    final stroke = (5.0 - (count - 3) * 0.3).clamp(2.5, 5.0);
    const outer = 0.42;
    const inner = 0.16;
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.0 : i / (count - 1);
      final radius = size.width * (outer - (outer - inner) * t);
      final track = Paint()
        ..color = Colors.black.withValues(alpha: 0.05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawCircle(center, radius, track);
      final progress = Paint()
        ..color = Color(stages[i].colorValue)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * (stages[i].percent / 100).clamp(0.0, 1.0),
        false,
        progress,
      );
    }
  }

  @override
  bool shouldRepaint(covariant MiniRingsPainter oldDelegate) =>
      oldDelegate.stages != stages;
}
