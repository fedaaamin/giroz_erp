import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDistributionList extends StatelessWidget {
  const HrDistributionList({
    super.key,
    required this.scheme,
    this.items = const [],
  });

  final ColorScheme scheme;
  final List<HrEmployeeDistributionItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) {
      return Text(
        l10n.hrDashboardNoDistributionData,
        style: TextStyle(color: scheme.onSurfaceVariant),
      );
    }

    return Column(
      children: items
          .map((row) {
            final value = (row.percentage / 100).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.departmentName.mock(context),
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        row.displayText,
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
                      value: value,
                      minHeight: 8,
                      color: AppColors.secondary,
                      backgroundColor: AppColors.secondary.withValues(
                        alpha: 0.12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class HrDistributionPie extends StatelessWidget {
  const HrDistributionPie({
    super.key,
    required this.scheme,
    this.items = const [],
    this.totalEmployees = 0,
  });

  final ColorScheme scheme;
  final List<HrEmployeeDistributionItem> items;
  final int totalEmployees;

  static const _colors = [
    AppColors.secondary,
    AppColors.accentAmber,
    AppColors.onSurface,
    AppColors.outlineVariant,
    AppColors.accentGreen,
    AppColors.danger,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) {
      return Text(
        l10n.hrDashboardNoDistributionData,
        style: TextStyle(color: scheme.onSurfaceVariant),
      );
    }

    final slices = [
      for (var i = 0; i < items.length; i++)
        (
          (items[i].percentage / 100).clamp(0.0, 1.0),
          _colors[i % _colors.length],
        ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            painter: HrPiePainter(slices: slices),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$totalEmployees',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    l10n.total,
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
            for (var i = 0; i < items.length; i++)
              HrPieLegend(
                _colors[i % _colors.length],
                '${items[i].departmentName} (${items[i].percentage.toStringAsFixed(0)}%)',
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
  const HrPiePainter({required this.slices});

  final List<(double, Color)> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.38;
    final rect = Rect.fromCircle(center: center, radius: radius);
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
  bool shouldRepaint(covariant HrPiePainter oldDelegate) =>
      oldDelegate.slices != slices;
}
