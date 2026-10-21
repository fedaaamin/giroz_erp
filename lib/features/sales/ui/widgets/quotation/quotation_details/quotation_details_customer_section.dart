import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_customer_subtitle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsCustomerSection extends StatelessWidget {
  const QuotationDetailsCustomerSection({
    super.key,
    required this.quotation,
  });

  final Quotation quotation;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSubtitle = _hasText(quotation.customerPhone) ||
        _hasText(quotation.customerEmail);
    final addressRows = <Widget>[];

    if (_hasText(quotation.billingAddress)) {
      addressRows.add(
        QuotationDetailsFieldRow(
          icon: Icons.home_outlined,
          label: l10n.billingAddress,
          value: quotation.billingAddress!,
          showDivider: _hasText(quotation.shippingAddress),
        ),
      );
    }
    if (_hasText(quotation.shippingAddress)) {
      addressRows.add(
        QuotationDetailsFieldRow(
          icon: Icons.local_shipping_outlined,
          label: l10n.shippingAddress,
          value: quotation.shippingAddress!,
          showDivider: false,
        ),
      );
    }

    return QuotationDetailsPanelCard(
      title: l10n.customerInformation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quotation.customerName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    if (hasSubtitle) ...[
                      const SizedBox(height: 6),
                      QuotationDetailsCustomerSubtitle(quotation: quotation),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (addressRows.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.3)),
            ...addressRows,
          ],
        ],
      ),
    );
  }
}
