import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_date_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreatedDeliveryDates extends StatelessWidget {
  const CreatedDeliveryDates({
    super.key,
    required this.delivery,
    this.onEditDeliveryDate,
  });

  final Delivery delivery;
  final VoidCallback? onEditDeliveryDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final shipDate = AppDateFormatter.short(
      delivery.deliveryDate,
      locale: locale,
    );
    final expected = delivery.expectedDate == null
        ? '—'
        : AppDateFormatter.short(delivery.expectedDate!, locale: locale);

    return Row(
      children: [
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.local_shipping_outlined,
            label: l10n.deliveryDate,
            value: shipDate,
            onEdit: onEditDeliveryDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.event_outlined,
            label: l10n.expectedDelivery,
            value: expected,
          ),
        ),
      ],
    );
  }
}
