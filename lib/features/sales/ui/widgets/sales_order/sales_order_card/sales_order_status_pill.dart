import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_style.dart';

class SalesOrderStatusPill extends StatelessWidget {
  const SalesOrderStatusPill({
    super.key,
    required this.style,
    required this.label,
  });

  final SalesOrderStatusStyle style;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.fg),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: style.fg,
            ),
          ),
        ],
      ),
    );
  }
}
