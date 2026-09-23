import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/sales_stage_pie_legend_column.dart';

class SalesStagePieLegend extends StatelessWidget {
  const SalesStagePieLegend({
    super.key,
    required this.stages,
    required this.labelColor,
  });

  final List<CrmSalesStage> stages;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final mid = (stages.length / 2).ceil();
    final left = stages.sublist(0, mid);
    final right = stages.sublist(mid);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SalesStagePieLegendColumn(
            stages: left,
            labelColor: labelColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SalesStagePieLegendColumn(
            stages: right,
            labelColor: labelColor,
          ),
        ),
      ],
    );
  }
}
