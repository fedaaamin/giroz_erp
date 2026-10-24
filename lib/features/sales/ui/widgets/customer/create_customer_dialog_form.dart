import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_state.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_address_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_communication_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_lookup_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_lookup_menu.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerDialogForm extends StatelessWidget {
  const CreateCustomerDialogForm({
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
    required this.onPaymentTerm,
    required this.onPaymentMethod,
    required this.onCountry,
    required this.onGovernment,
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
  final ValueChanged<String?> onPaymentTerm;
  final ValueChanged<String?> onPaymentMethod;
  final ValueChanged<String?> onCountry;
  final ValueChanged<String?> onGovernment;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerCreateCubit, CustomerCreateState>(
      builder: (context, state) => _fields(context, state),
    );
  }

  Widget _fields(BuildContext context, CustomerCreateState state) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      children: [
        CreateCustomerTextField(
          label: l10n.customerName,
          hint: l10n.customerName,
          controller: nameCtrl,
          errorText: nameError,
        ),
        const SizedBox(height: 12),
        CreateCustomerTextField(
          label: l10n.representativeName,
          hint: l10n.representativeName,
          controller: representativeCtrl,
        ),
        const SizedBox(height: 12),
        CreateCustomerLookupMenu(
          label: l10n.paymentTerms,
          hint: l10n.pleaseChoosePaymentTerm,
          options: state.paymentTerms,
          pageNumber: state.paymentTermsPage,
          hasNextPage: state.paymentTermsHasNext,
          loadPage: context.read<CustomerCreateCubit>().loadPaymentTermsPage,
          selectedId: paymentTermId,
          onSelected: onPaymentTerm,
        ),
        const SizedBox(height: 12),
        CreateCustomerLookupField(
          label: l10n.customerPaymentMethod,
          hint: l10n.pleaseChooseCustomerPaymentMethod,
          value: paymentMethodId,
          options: state.paymentMethods,
          onChanged: onPaymentMethod,
        ),
        const SizedBox(height: 16),
        CreateCustomerAddressSection(
          addressCtrl: addressCtrl,
          countries: state.countries,
          countriesPage: state.countriesPage,
          countriesHasNext: state.countriesHasNext,
          loadCountriesPage: context
              .read<CustomerCreateCubit>()
              .loadCountriesPage,
          countryId: countryId,
          governmentId: governmentId,
          onCountry: onCountry,
          onGovernment: onGovernment,
        ),
        const SizedBox(height: 16),
        CreateCustomerCommunicationSection(phoneCtrl: phoneCtrl),
      ],
    );
  }
}
