import 'package:flutter/material.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AddQuotationLineItemTextField(
          label: l10n.dimensions,
          controller: dimensionsController,
        ),
        const SizedBox(height: 12),
        AddQuotationLineItemTextField(
          label: l10n.additionalInfo,
          controller: additionalInfoController,
        ),
      ],
    );
  }
}
