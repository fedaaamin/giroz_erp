import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

class HrDistributionList extends StatelessWidget {
  const HrDistributionList({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Engineering', 0.42, '42% (539)'),
      ('Operations', 0.28, '28% (359)'),
      ('Marketing', 0.15, '15% (192)'),
      ('Customer Support', 0.10, '10% (128)'),
    ];
    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hrDashboardText(context, row.$1),
                      style: TextStyle(fontSize: 14, color: scheme.onSurface),
                    ),
                  ),
                  Text(
                    row.$3,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: row.$2,
                  minHeight: 8,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}

class HrDistributionPie extends StatelessWidget {
  const HrDistributionPie({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            painter: HrPiePainter(),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '1,284',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    hrDashboardText(context, 'TOTAL'),
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.6,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            HrPieLegend(
              AppColors.secondary,
              hrDashboardText(context, 'Eng (42%)'),
              scheme,
            ),
            HrPieLegend(
              AppColors.accentAmber,
              hrDashboardText(context, 'Ops (28%)'),
              scheme,
            ),
            HrPieLegend(
              AppColors.onSurface,
              hrDashboardText(context, 'Mkt (15%)'),
              scheme,
            ),
            HrPieLegend(
              AppColors.outlineVariant,
              hrDashboardText(context, 'Supp (15%)'),
              scheme,
            ),
          ],
        ),
      ],
    );
  }
}

class HrPieLegend extends StatelessWidget {
  const HrPieLegend(this.color, this.label, this.scheme, {super.key});

  final Color color;
  final String label;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class HrPiePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.38;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const slices = [
      (0.42, AppColors.secondary),
      (0.28, AppColors.accentAmber),
      (0.15, AppColors.onSurface),
      (0.15, AppColors.outlineVariant),
    ];
    var start = -90.0 * 3.1415926535 / 180;
    for (final s in slices) {
      final sweep = s.$1 * 2 * 3.1415926535;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = s.$2
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
