import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationLineItemSavedFields extends StatelessWidget {
  const QuotationLineItemSavedFields({super.key, required this.item});

  final SalesOrderLineItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modules = context.watch<CompanyConfigCubit>().state.modules;
    final dimensions = item.dimensionsText.trim();
    final additionalInfo = item.additionalInfo.trim();
    if (!modules.itemDimensions && !modules.hasAdditionalColumn) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modules.itemDimensions) ...[
          const SizedBox(height: 12),
          QuotationDetailsFieldCell(
            icon: Icons.straighten_outlined,
            label: l10n.dimensions,
            value: dimensions.isEmpty ? '—' : dimensions,
            maxLines: 6,
          ),
        ],
        if (modules.hasAdditionalColumn) ...[
          const SizedBox(height: 12),
          QuotationDetailsFieldCell(
            icon: Icons.notes_outlined,
            label: l10n.additionalInfo,
            value: additionalInfo.isEmpty ? '—' : additionalInfo,
            maxLines: 6,
          ),
        ],
      ],
    );
  }
}
