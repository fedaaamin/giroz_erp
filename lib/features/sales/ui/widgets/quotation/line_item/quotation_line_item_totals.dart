import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/line_item/quotation_line_item_detail_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationLineItemTotals extends StatelessWidget {
  const QuotationLineItemTotals({
    super.key,
    required this.item,
    required this.currency,
    required this.money,
  });

  final SalesOrderLineItem item;
  final String currency;
  final NumberFormat money;

  String _money(double value) => '${money.format(value)} $currency';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allowItemDiscount = context
        .watch<CompanyConfigCubit>()
        .state
        .modules
        .salesOrderPerItemDiscount;
    final lines = <(String, String)>[
      if (allowItemDiscount) ...[
        (l10n.discountValue, _money(item.discountValue)),
        (l10n.discountPercent, money.format(item.discountPercent)),
        (l10n.totalBeforeDiscount, _money(item.subtotalBeforeDiscount)),
        (l10n.subtotalAfterDiscount, _money(item.subtotalAfterDiscount)),
      ],
      (l10n.tax, _money(item.apiTaxAmount)),
      (l10n.deductionAmount, _money(item.deductionTaxAmount)),
      (l10n.totalAmount, _money(item.apiTotalAmount)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < lines.length; index++)
          QuotationLineItemDetailRow(
            label: lines[index].$1,
            value: lines[index].$2,
            isFirst: index == 0,
            emphasize: index == lines.length - 1,
          ),
      ],
    );
  }
}
