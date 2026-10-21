import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card_accent.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card_meta_strip.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card_reason.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_status.dart';
import 'package:intl/intl.dart';

class ReturnCard extends StatelessWidget {
  const ReturnCard({
    super.key,
    required this.salesReturn,
    this.onTap,
  });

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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Ink(
        decoration: _cardDecoration(scheme, isDark, status, radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReturnCardAccent(status: status),
                Expanded(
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
                          amount: NumberFormat('#,##0.00').format(
                            salesReturn.amount,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration(
  ColorScheme scheme,
  bool isDark,
  SalesOrderStatusStyle status,
  double radius,
) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [scheme.surfaceContainerHigh, scheme.surface]
          : [Colors.white, const Color(0xFFF7FAFF)],
    ),
    border: Border.all(
      color: status.accent.withValues(alpha: isDark ? 0.35 : 0.18),
    ),
    boxShadow: [
      BoxShadow(
        color: status.accent.withValues(alpha: isDark ? 0.12 : 0.08),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
