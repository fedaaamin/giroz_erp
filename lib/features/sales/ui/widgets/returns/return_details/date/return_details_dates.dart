import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_date_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsDates extends StatelessWidget {
  const ReturnDetailsDates({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final delivery = salesReturn.deliveryNumber.trim();

    return Row(
      children: [
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.calendar_today_outlined,
            label: l10n.returnDate,
            value: AppDateFormatter.short(
              salesReturn.returnDate,
              locale: locale,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.local_shipping_outlined,
            label: l10n.logistics,
            value: delivery.isEmpty ? '—' : delivery,
          ),
        ),
      ],
    );
  }
}
