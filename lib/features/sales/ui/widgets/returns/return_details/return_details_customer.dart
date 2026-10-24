import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_contact.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsCustomer extends StatelessWidget {
  const ReturnDetailsCustomer({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSubtitle =
        _hasText(salesReturn.phone) || _hasText(salesReturn.email);
    final hasBilling = _hasText(salesReturn.billingAddress);
    final hasShipping = _hasText(salesReturn.shippingAddress);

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
                      salesReturn.customerName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    if (hasSubtitle) ...[
                      const SizedBox(height: 6),
                      ReturnDetailsContact(salesReturn: salesReturn),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (hasBilling || hasShipping) ...[
            const SizedBox(height: 14),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.3)),
            if (hasBilling)
              QuotationDetailsFieldRow(
                icon: Icons.home_outlined,
                label: l10n.billingAddress,
                value: salesReturn.billingAddress!,
                showDivider: hasShipping,
              ),
            if (hasShipping)
              QuotationDetailsFieldRow(
                icon: Icons.local_shipping_outlined,
                label: l10n.shippingAddress,
                value: salesReturn.shippingAddress!,
                showDivider: false,
              ),
          ],
        ],
      ),
    );
  }
}
