import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card/design/card_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card/return_card_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card/return_card_meta_strip.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card/return_card_reason.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_pill.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_style.dart';
import 'package:intl/intl.dart';

class ReturnCard extends StatelessWidget {
  const ReturnCard({super.key, required this.salesReturn, this.onTap});

  final SalesReturn salesReturn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = salesOrderStatusStyle(salesReturn.status, isDark);
    const radius = 20.0;
    final delivery = salesReturn.deliveryNumber.trim();
    final order = salesReturn.orderNumber.trim();
    final reason = salesReturn.reason?.trim() ?? '';

    return Container(
      decoration: cardDecoration(scheme, isDark, status, radius),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ReturnCardHeader(
                        number: salesReturn.number,
                        customerName: salesReturn.customerName,
                        reference: delivery.isEmpty ? order : delivery,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SalesOrderStatusPill(
                      style: status,
                      label: salesReturn.status,
                    ),
                  ],
                ),
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ReturnCardReason(reason: reason),
                ],
                const SizedBox(height: 14),
                ReturnCardMetaStrip(
                  returnDate: salesReturn.returnDate,
                  amount: NumberFormat('#,##0.00').format(salesReturn.amount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


