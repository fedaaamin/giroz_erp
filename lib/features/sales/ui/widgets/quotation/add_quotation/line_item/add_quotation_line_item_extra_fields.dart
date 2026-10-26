import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationLineItemExtraFields extends StatelessWidget {
  const AddQuotationLineItemExtraFields({
    super.key,
    required this.dimensionsController,
    required this.additionalInfoController,
  });

  final TextEditingController dimensionsController;
  final TextEditingController additionalInfoController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modules = context.watch<CompanyConfigCubit>().state.modules;
    if (!modules.itemDimensions && !modules.hasAdditionalColumn) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modules.itemDimensions) ...[
          const SizedBox(height: 12),
          AddQuotationLineItemTextField(
            label: l10n.dimensions,
            controller: dimensionsController,
          ),
        ],
        if (modules.hasAdditionalColumn) ...[
          const SizedBox(height: 12),
          AddQuotationLineItemTextField(
            label: l10n.additionalInfo,
            controller: additionalInfoController,
          ),
        ],
      ],
    );
  }
}
