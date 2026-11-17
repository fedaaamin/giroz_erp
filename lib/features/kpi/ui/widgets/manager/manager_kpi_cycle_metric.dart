import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_score_metric.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiCycleMetric extends StatelessWidget {
  const ManagerKpiCycleMetric({
    super.key,
    required this.label,
    required this.value,
    required this.background,
    required this.border,
    required this.labelColor,
    required this.valueColor,
  });

  final String label;
  final int? value;
  final Color background;
  final Color border;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: KpiScoreMetric(
        label: label,
        value: value,
        emptyLabel: l10n.notAvailable,
        labelColor: labelColor,
        valueColor: valueColor,
        fontSize: 16,
        centered: true,
      ),
    );
  }
}
