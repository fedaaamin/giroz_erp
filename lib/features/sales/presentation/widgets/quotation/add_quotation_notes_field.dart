import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationNotesField extends StatelessWidget {
  const AddQuotationNotesField({
    super.key,
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(l10n.internalNotes),
        TextField(
          controller: controller,
          maxLines: 4,
          decoration: salesFieldDecoration(
            context,
            hint: l10n.specialInstructionsHint,
          ),
        ),
      ],
    );
  }
}
