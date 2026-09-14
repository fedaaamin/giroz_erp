import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';


class HrLeaveRequestsPreview extends StatelessWidget {
  const HrLeaveRequestsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = const [
      ('Elena Rodriguez', 'Annual', 'Pending'),
      ('Michael Chen', 'Sick', 'Approved'),
      ('Sara Ahmed', 'Unpaid', 'Pending'),
    ];

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.$1,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  hrDashboardText(context, item.$2),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.$3 == 'Pending'
                        ? AppColors.accentAmber.withValues(alpha: 0.15)
                        : AppColors.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    hrDashboardText(context, item.$3),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.$3 == 'Pending'
                          ? AppColors.accentAmber
                          : AppColors.accentGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}


class HrPayrollBars extends StatelessWidget {
  const HrPayrollBars({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const labels = ['Finance', 'HR', 'Sales', 'Eng'];
    const tips = ['\$75k', '\$185k', '\$120k', '\$145k'];
    const heights = [0.35, 0.85, 0.55, 0.65];
    const colors = [
      AppColors.danger,
      AppColors.onSurface,
      AppColors.accentAmber,
      AppColors.secondary,
    ];

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(labels.length, (i) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Tooltip(
                        message: tips[i],
                        child: FractionallySizedBox(
                          heightFactor: heights[i],
                          widthFactor: 0.65,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors[i],
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hrDashboardText(context, labels[i]),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}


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

    drawLine(const [0.225, 0.225, 0.225, 0.225, 0.225], AppColors.secondary,
        dashed: true);
    drawLine(
        const [0.875, 0.90, 0.80, 0.875, 0.975], AppColors.danger);
    drawLine(
        const [0.325, 0.375, 0.275, 0.375, 0.25], AppColors.accentGreen);
  }

  @override
  bool shouldRepaint(covariant HrAttendancePainter oldDelegate) => false;
}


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
            HrPieLegend(AppColors.secondary, hrDashboardText(context, 'Eng (42%)'), scheme),
            HrPieLegend(
              AppColors.accentAmber,
              hrDashboardText(context, 'Ops (28%)'),
              scheme,
            ),
            HrPieLegend(AppColors.onSurface, hrDashboardText(context, 'Mkt (15%)'), scheme),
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


class HrPayslipBars extends StatelessWidget {
  const HrPayslipBars({super.key, required this.scheme});
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const groups = [
      [0.60, 0.45, 0.15],
      [0.62, 0.47, 0.10],
      [0.75, 0.55, 0.35],
      [0.58, 0.42, 0.12],
    ];
    const labels = ['JAN', 'FEB', 'MAR', 'APR'];
    const colors = [
      AppColors.danger,
      AppColors.accentGreen,
      AppColors.accentAmber,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(groups.length, (i) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (j) {
                          final barW = (constraints.maxWidth / 3).clamp(4.0, 10.0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              width: barW,
                              height: constraints.maxHeight * groups[i][j],
                              decoration: BoxDecoration(
                                color: colors[j],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hrDashboardText(context, labels[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}


class HrPayslipLegend extends StatelessWidget {
  const HrPayslipLegend({super.key, required this.scheme});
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
      spacing: 16,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        item(AppColors.danger, hrDashboardText(context, 'Gross Salary')),
        item(AppColors.accentGreen, hrDashboardText(context, 'Net Salary')),
        item(AppColors.accentAmber, hrDashboardText(context, 'Bonuses')),
      ],
    );
  }
}
