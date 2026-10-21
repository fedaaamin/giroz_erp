import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog_form.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog_title.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_save_button.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerDialogBody extends StatelessWidget {
  const CreateCustomerDialogBody({
    super.key,
    required this.nameCtrl,
    required this.representativeCtrl,
    required this.addressCtrl,
    required this.phoneCtrl,
    required this.nameError,
    required this.paymentTermId,
    required this.paymentMethodId,
    required this.countryId,
    required this.governmentId,
    required this.saving,
    required this.errorText,
    required this.onPaymentTerm,
    required this.onPaymentMethod,
    required this.onCountry,
    required this.onGovernment,
    required this.onClose,
    required this.onSave,
  });

  final TextEditingController nameCtrl;
  final TextEditingController representativeCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController phoneCtrl;
  final String? nameError;
  final String? paymentTermId;
  final String? paymentMethodId;
  final String? countryId;
  final String? governmentId;
  final bool saving;
  final String? errorText;
  final ValueChanged<String?> onPaymentTerm;
  final ValueChanged<String?> onPaymentMethod;
  final ValueChanged<String?> onCountry;
  final ValueChanged<String?> onGovernment;
  final VoidCallback onClose;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CreateCustomerDialogTitle(onClose: onClose),
        Expanded(child: _form()),
        if (errorText != null) _error(context, errorText!),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: CreateCustomerSaveButton(
            label: AppLocalizations.of(context).save,
            saving: saving,
            onPressed: onSave,
          ),
        ),
      ],
    );
  }

  Widget _form() {
    return CreateCustomerDialogForm(
      nameCtrl: nameCtrl,
      representativeCtrl: representativeCtrl,
      addressCtrl: addressCtrl,
      phoneCtrl: phoneCtrl,
      nameError: nameError,
      paymentTermId: paymentTermId,
      paymentMethodId: paymentMethodId,
      countryId: countryId,
      governmentId: governmentId,
      onPaymentTerm: onPaymentTerm,
      onPaymentMethod: onPaymentMethod,
      onCountry: onCountry,
      onGovernment: onGovernment,
    );
  }

  Widget _error(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
