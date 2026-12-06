import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_date_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_status_box.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddSalesOrderFields extends StatelessWidget {
  const AddSalesOrderFields({
    super.key,
    required this.customerId,
    required this.customers,
    required this.customersPageNumber,
    required this.customersHasNextPage,
    required this.loadCustomersPage,
    required this.onCustomerSelected,
    required this.onCreateCustomer,
    this.onCustomersPageLoaded,
    required this.currencyId,
    required this.currencies,
    required this.onCurrency,
    required this.paymentTermId,
    required this.paymentTerms,
    required this.onPaymentTerm,
    required this.salesId,
    this.salesLabel,
    required this.salesUsers,
    required this.salesUsersPageNumber,
    required this.salesUsersHasNextPage,
    required this.loadSalesUsersPage,
    required this.onSalesUserSelected,
    this.onSalesUsersPageLoaded,
    required this.status,
    required this.orderDate,
    required this.expectedDelivery,
    required this.quotationCtrl,
    this.quotationRequired = false,
    this.quotationId,
    this.quotations = const [],
    this.quotationsPageNumber = 1,
    this.quotationsHasNextPage = false,
    this.loadQuotationsPage,
    this.onQuotationSelected,
    this.onQuotationsPageLoaded,
    required this.onPickOrderDate,
    required this.onPickExpected,
  });

  final String? customerId;
  final List<QuotationLookupOption> customers;
  final int customersPageNumber;
  final bool customersHasNextPage;
  final QuotationLookupPageLoader loadCustomersPage;
  final ValueChanged<QuotationLookupDropdownResult> onCustomerSelected;
  final VoidCallback onCreateCustomer;
  final ValueChanged<QuotationLookupDropdownResult>? onCustomersPageLoaded;
  final String? currencyId;
  final List<QuotationLookupOption> currencies;
  final ValueChanged<String> onCurrency;
  final String? paymentTermId;
  final List<QuotationLookupOption> paymentTerms;
  final ValueChanged<String?> onPaymentTerm;
  final String? salesId;
  final String? salesLabel;
  final List<QuotationLookupOption> salesUsers;
  final int salesUsersPageNumber;
  final bool salesUsersHasNextPage;
  final QuotationLookupPageLoader loadSalesUsersPage;
  final ValueChanged<QuotationLookupDropdownResult> onSalesUserSelected;
  final ValueChanged<QuotationLookupDropdownResult>? onSalesUsersPageLoaded;
  final String? status;
  final DateTime orderDate;
  final DateTime? expectedDelivery;
  final TextEditingController quotationCtrl;
  final bool quotationRequired;
  final String? quotationId;
  final List<QuotationLookupOption> quotations;
  final int quotationsPageNumber;
  final bool quotationsHasNextPage;
  final QuotationLookupPageLoader? loadQuotationsPage;
  final ValueChanged<QuotationLookupDropdownResult>? onQuotationSelected;
  final ValueChanged<QuotationLookupDropdownResult>? onQuotationsPageLoaded;
  final VoidCallback onPickOrderDate;
  final VoidCallback onPickExpected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();
    final claims = context.watch<ClaimsCubit>().state;
    final canListCustomers = SalesClaimAccess.canListCustomers(claims);
    final canCreateCustomer = SalesClaimAccess.canCreateCustomer(claims);
    final statusLabel = (status == null || status!.trim().isEmpty)
        ? 'Draft'
        : status!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SalesDateButton(
                title: l10n.orderDate,
                label: dateFmt.format(orderDate),
                onTap: onPickOrderDate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SalesDateButton(
                title: l10n.expectedDelivery,
                label: expectedDelivery == null
                    ? '—'
                    : dateFmt.format(expectedDelivery!),
                onTap: onPickExpected,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SalesDropdownField<String>(
                label: l10n.currency,
                value: currencyId,
                items: _menuItems(currencies),
                onChanged: (value) {
                  if (value != null) onCurrency(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AddSalesOrderStatusBox(label: statusLabel, isDark: isDark),
            ),
          ],
        ),
        const SizedBox(height: 14),
        QuotationLookupDropdown(
          label: l10n.customerName,
          hint: l10n.selectCustomer,
          items: canListCustomers ? customers : const [],
          pageNumber: customersPageNumber,
          hasNextPage: canListCustomers && customersHasNextPage,
          loadPage: loadCustomersPage,
          selectedId: customerId,
          valueLabel: _nameForId(customers, customerId),
          onSelected: onCustomerSelected,
          onPageLoaded: onCustomersPageLoaded,
          enabled: canListCustomers,
          createLabel: l10n.createNewCustomer,
          onCreate: canCreateCustomer ? onCreateCustomer : null,
        ),
        const SizedBox(height: 14),
        if (quotationRequired &&
            loadQuotationsPage != null &&
            onQuotationSelected != null)
          QuotationLookupDropdown(
            label: l10n.quotationNumber,
            hint: l10n.selectQuotation,
            items: quotations,
            pageNumber: quotationsPageNumber,
            hasNextPage: quotationsHasNextPage,
            loadPage: loadQuotationsPage!,
            selectedId: quotationId,
            valueLabel: _nameForId(quotations, quotationId),
            onSelected: onQuotationSelected!,
            onPageLoaded: onQuotationsPageLoaded,
          )
        else ...[
          SalesFormLabel(l10n.quotationNumberOptional),
          TextField(
            controller: quotationCtrl,
            decoration: salesFieldDecoration(context, hint: 'e.g. QTN-8826'),
          ),
        ],
        const SizedBox(height: 14),
        QuotationLookupDropdown(
          key: ValueKey('associated_$salesId'),
          label: l10n.associatedBy,
          hint: l10n.selectUser,
          items: salesUsers,
          pageNumber: salesUsersPageNumber,
          hasNextPage: salesUsersHasNextPage,
          loadPage: loadSalesUsersPage,
          selectedId: salesId,
          valueLabel: _nameForId(salesUsers, salesId) ?? salesLabel,
          onSelected: onSalesUserSelected,
          onPageLoaded: onSalesUsersPageLoaded,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          key: ValueKey('payment_term_${paymentTermId}_${paymentTerms.length}'),
          label: l10n.paymentTerms,
          value: paymentTermId,
          hint: l10n.paymentTerms,
          items: _menuItems(paymentTerms),
          onChanged: onPaymentTerm,
        ),
      ],
    );
  }
}

List<DropdownMenuItem<String>> _menuItems(List<QuotationLookupOption> options) {
  return [
    for (final option in options)
      if (option.id.trim().isNotEmpty)
        DropdownMenuItem(
          value: option.id,
          child: Text(option.name, overflow: TextOverflow.ellipsis),
        ),
  ];
}

String? _nameForId(List<QuotationLookupOption> options, String? id) {
  if (id == null || id.trim().isEmpty) return null;
  for (final option in options) {
    if (option.id == id) return option.name;
  }
  return null;
}
