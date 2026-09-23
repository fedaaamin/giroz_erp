import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/sales_stage_pie_legend.dart';

class SalesStagesPieChart extends StatelessWidget {
  const SalesStagesPieChart({super.key, required this.stages});

  final List<CrmSalesStage> stages;

  @override
  Widget build(BuildContext context) {
    if (stages.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final total = stages.fold<double>(0, (sum, stage) => sum + stage.amount);

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 0,
              startDegreeOffset: -90,
              sections: [
                for (final stage in stages) _section(stage, total),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SalesStagePieLegend(
          stages: stages,
          labelColor: scheme.onSurface,
        ),
      ],
    );
  }

  PieChartSectionData _section(CrmSalesStage stage, double total) {
    final color = Color(stage.colorValue);
    final share = total <= 0 ? 0.0 : (stage.amount / total) * 100;
    final titleColor =
        color.computeLuminance() < 0.45 ? Colors.white : const Color(0xFF2C2C2C);

    return PieChartSectionData(
      value: stage.amount <= 0 ? 0.01 : stage.amount,
      color: color,
      radius: 98,
      showTitle: share >= 7,
      title: '${stage.displayLabel}\n${stage.displayValue}',
      titleStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: titleColor,
        height: 1.2,
      ),
      titlePositionPercentageOffset: 0.62,
    );
  }
}
