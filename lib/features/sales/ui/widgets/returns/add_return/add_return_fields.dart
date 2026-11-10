import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/return_date_button.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

class AddReturnFields extends StatelessWidget {
  const AddReturnFields({
    super.key,
    required this.returnDate,
    required this.onPickDate,
    required this.customers,
    required this.customersPage,
    required this.customersHasNext,
    required this.loadCustomersPage,
    this.onCustomersPage,
    required this.customerId,
    required this.customerName,
    required this.onCustomer,
    required this.deliveries,
    required this.deliveriesPage,
    required this.deliveriesHasNext,
    required this.loadDeliveriesPage,
    this.onDeliveriesPage,
    required this.deliveryId,
    required this.deliveryNumber,
    required this.onDelivery,
    required this.notesController,
    required this.deliveryMenuKey,
  });

  final DateTime returnDate;
  final VoidCallback onPickDate;
  final List<QuotationLookupOption> customers;
  final int customersPage;
  final bool customersHasNext;
  final QuotationLookupPageLoader loadCustomersPage;
  final ValueChanged<QuotationLookupDropdownResult>? onCustomersPage;
  final String? customerId;
  final String customerName;
  final ValueChanged<QuotationLookupDropdownResult> onCustomer;
  final List<QuotationLookupOption> deliveries;
  final int deliveriesPage;
  final bool deliveriesHasNext;
  final QuotationLookupPageLoader loadDeliveriesPage;
  final ValueChanged<QuotationLookupDropdownResult>? onDeliveriesPage;
  final String? deliveryId;
  final String deliveryNumber;
  final ValueChanged<QuotationLookupDropdownResult> onDelivery;
  final TextEditingController notesController;
  final String deliveryMenuKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canListCustomers = SalesClaimAccess.canListCustomers(
      context.watch<ClaimsCubit>().state,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(l10n.returnDate),
        ReturnDateButton(
          label: DateFormat.yMMMd().format(returnDate),
          onTap: onPickDate,
        ),
        const SizedBox(height: 14),
        QuotationLookupDropdown(
          label: l10n.customer,
          hint: l10n.selectCustomerHint,
          items: canListCustomers ? customers : const [],
          selectedId: customerId,
          valueLabel: customerName,
          pageNumber: customersPage,
          hasNextPage: canListCustomers && customersHasNext,
          loadPage: loadCustomersPage,
          onSelected: onCustomer,
          onPageLoaded: onCustomersPage,
          enabled: canListCustomers,
        ),
        const SizedBox(height: 14),
        QuotationLookupDropdown(
          key: ValueKey(deliveryMenuKey),
          label: l10n.deliveryOrder,
          hint: l10n.chooseDeliveryOrder,
          items: deliveries,
          selectedId: deliveryId,
          valueLabel: deliveryNumber,
          pageNumber: deliveriesPage,
          hasNextPage: deliveriesHasNext,
          loadPage: loadDeliveriesPage,
          onSelected: onDelivery,
          onPageLoaded: onDeliveriesPage,
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.description),
        TextField(
          controller: notesController,
          minLines: 2,
          maxLines: 4,
          decoration: salesFieldDecoration(context),
        ),
      ],
    );
  }
}
