import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';

class SalesStagePieLegendItem extends StatelessWidget {
  const SalesStagePieLegendItem({
    super.key,
    required this.stage,
    required this.labelColor,
  });

  final CrmSalesStage stage;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${stage.displayLabel}: ${stage.displayValue}',
      waitDuration: const Duration(milliseconds: 250),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Color(stage.colorValue),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              stage.displayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            stage.displayValue,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(stage.colorValue),
            ),
          ),
        ],
      ),
    );
  }
}
