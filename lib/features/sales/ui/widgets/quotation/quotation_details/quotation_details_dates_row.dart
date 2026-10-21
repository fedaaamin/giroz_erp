import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_date_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsDatesRow extends StatelessWidget {
  const QuotationDetailsDatesRow({super.key, required this.quotation});

  final Quotation quotation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final startDate = AppDateFormatter.short(
      quotation.createdAt,
      locale: locale,
    );
    final expiryDate = quotation.expiryDate == null
        ? '—'
        : AppDateFormatter.short(quotation.expiryDate!, locale: locale);

    return Row(
      children: [
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.calendar_today_outlined,
            label: l10n.startDate,
            value: startDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuotationDetailsDateItem(
            icon: Icons.event_busy_outlined,
            label: l10n.expiryDateLabel,
            value: expiryDate,
          ),
        ),
      ],
    );
  }
}
