import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_date_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsDatesRow extends StatelessWidget {
  const OrderDetailsDatesRow({super.key, required this.order});

  final SalesOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final orderDate = AppDateFormatter.short(order.orderDate, locale: locale);
    final deliveryDate = order.expectedDelivery == null
        ? '—'
        : AppDateFormatter.short(order.expectedDelivery!, locale: locale);

    return Row(
      children: [
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.calendar_today_outlined,
            label: l10n.orderDate,
            value: orderDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.local_shipping_outlined,
            label: l10n.expectedDelivery,
            value: deliveryDate,
          ),
        ),
      ],
    );
  }
}
