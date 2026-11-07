import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_cycle_metric.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ManagerKpiCycleCard extends StatelessWidget {
  const ManagerKpiCycleCard({
    super.key,
    required this.score,
    required this.dateFmt,
    required this.isDark,
    required this.scheme,
    required this.l10n,
    this.onTap,
  });

  final ManagerKpiScore score;
  final DateFormat dateFmt;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  static const _softBg = Color(0xFFF0FDF4);
  static const _softBorder = Color(0xFFDCFCE7);
  static const _softText = Color(0xFF16A34A);
  static const _softLabel = Color(0xFF166534);
  static const _neutralBg = Color(0xFFF8FAFC);
  static const _neutralBorder = Color(0xFFF1F5F9);
  static const _neutralLabel = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.28)
                  : Colors.white,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF004AC6).withValues(alpha: 0.07),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _range(score.startDate, score.endDate),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.hrKpi,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ManagerKpiStatusChip(statusName: score.statusName),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ManagerKpiCycleMetric(
                      label: l10n.total,
                      value: score.totalScore,
                      background: _neutralBg,
                      border: _neutralBorder,
                      labelColor: _neutralLabel,
                      valueColor: const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ManagerKpiCycleMetric(
                      label: l10n.employee,
                      value: score.totalEmployeeScore,
                      background: _softBg,
                      border: _softBorder,
                      labelColor: _softLabel,
                      valueColor: _softText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ManagerKpiCycleMetric(
                      label: l10n.manager,
                      value: score.totalManagerScore,
                      background: const Color(0xFFEEF2FF),
                      border: const Color(0xFFDDE4FF),
                      labelColor: AppColors.secondary,
                      valueColor: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _range(DateTime start, DateTime end) {
    return '${dateFmt.format(start)} - ${dateFmt.format(end)}';
  }
}
