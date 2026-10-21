import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_customer_subtitle.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsCustomerSection extends StatelessWidget {
  const OrderDetailsCustomerSection({super.key, required this.order});

  final SalesOrder order;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSubtitle =
        _hasText(order.primaryContact) || _hasText(order.customerEmail);
    final addressRows = <Widget>[];

    if (_hasText(order.billingAddress)) {
      addressRows.add(
        QuotationDetailsFieldRow(
          icon: Icons.home_outlined,
          label: l10n.billingAddress,
          value: order.billingAddress!,
          showDivider: _hasText(order.shippingAddress),
        ),
      );
    }
    if (_hasText(order.shippingAddress)) {
      addressRows.add(
        QuotationDetailsFieldRow(
          icon: Icons.local_shipping_outlined,
          label: l10n.shippingAddress,
          value: order.shippingAddress!,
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
                      order.customerName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    if (hasSubtitle) ...[
                      const SizedBox(height: 6),
                      OrderDetailsCustomerSubtitle(order: order),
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
