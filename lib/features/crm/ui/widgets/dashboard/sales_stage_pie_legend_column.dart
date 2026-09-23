import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/sales_stage_pie_legend_item.dart';

class SalesStagePieLegendColumn extends StatelessWidget {
  const SalesStagePieLegendColumn({
    super.key,
    required this.stages,
    required this.labelColor,
  });

  final List<CrmSalesStage> stages;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          SalesStagePieLegendItem(stage: stages[i], labelColor: labelColor),
        ],
      ],
    );
  }
}
