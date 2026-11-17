import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_score_metric.dart';

class EmployeeKpiListMetric extends StatelessWidget {
  const EmployeeKpiListMetric({
    super.key,
    required this.label,
    required this.value,
    required this.scheme,
    required this.emptyLabel,
  });

  final String label;
  final int? value;
  final ColorScheme scheme;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    return KpiScoreMetric(
      label: label,
      value: value,
      emptyLabel: emptyLabel,
      labelColor: scheme.onSurfaceVariant,
    );
  }
}
