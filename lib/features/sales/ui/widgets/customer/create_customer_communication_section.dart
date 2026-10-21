import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_section_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerCommunicationSection extends StatelessWidget {
  const CreateCustomerCommunicationSection({
    super.key,
    required this.phoneCtrl,
  });

  final TextEditingController phoneCtrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CreateCustomerSectionCard(
      title: l10n.communication,
      child: CreateCustomerTextField(
        label: l10n.phoneNumber,
        hint: l10n.phoneNumber,
        controller: phoneCtrl,
        keyboardType: TextInputType.phone,
      ),
    );
  }
}
