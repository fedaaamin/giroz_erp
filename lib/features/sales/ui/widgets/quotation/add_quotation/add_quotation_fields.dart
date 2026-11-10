import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_date_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

class AddQuotationFields extends StatelessWidget {
  const AddQuotationFields({
    super.key,
    required this.startDate,
    required this.expiryDate,
    required this.currencyId,
    required this.customerId,
    required this.leadId,
    required this.salesId,
    required this.paymentTermId,
    required this.currencies,
    required this.customers,
    required this.customersPageNumber,
    required this.customersHasNextPage,
    required this.loadCustomersPage,
    required this.leads,
    required this.salesUsers,
    required this.salesUsersPageNumber,
    required this.salesUsersHasNextPage,
    required this.loadSalesUsersPage,
    required this.paymentTerms,
    required this.lockLead,
    this.showLead = true,
    required this.onPickStart,
    required this.onPickExpiry,
    required this.onCurrency,
    required this.onCustomerSelected,
    required this.onCreateCustomer,
    this.onCustomersPageLoaded,
    required this.onLead,
    required this.onSalesUserSelected,
    this.onSalesUsersPageLoaded,
    required this.onPaymentTerm,
  });

  final DateTime startDate;
  final DateTime expiryDate;
  final String? currencyId;
  final String? customerId;
  final String? leadId;
  final String? salesId;
  final String? paymentTermId;

  final List<QuotationLookupOption> currencies;
  final List<QuotationLookupOption> customers;
  final int customersPageNumber;
  final bool customersHasNextPage;
  final QuotationLookupPageLoader loadCustomersPage;
  final List<QuotationLookupOption> leads;
  final List<QuotationLookupOption> salesUsers;
  final int salesUsersPageNumber;
  final bool salesUsersHasNextPage;
  final QuotationLookupPageLoader loadSalesUsersPage;
  final List<QuotationLookupOption> paymentTerms;

  final bool lockLead;
  final bool showLead;
  final VoidCallback onPickStart;
  final VoidCallback onPickExpiry;
  final ValueChanged<String> onCurrency;
  final ValueChanged<QuotationLookupDropdownResult> onCustomerSelected;
  final VoidCallback onCreateCustomer;
  final ValueChanged<QuotationLookupDropdownResult>? onCustomersPageLoaded;
  final ValueChanged<String?> onLead;
  final ValueChanged<QuotationLookupDropdownResult> onSalesUserSelected;
  final ValueChanged<QuotationLookupDropdownResult>? onSalesUsersPageLoaded;
  final ValueChanged<String?> onPaymentTerm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();
    final claims = context.watch<ClaimsCubit>().state;
    final canListCustomers = SalesClaimAccess.canListCustomers(claims);
    final canCreateCustomer = SalesClaimAccess.canCreateCustomer(claims);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SalesDateButton(
                title: l10n.startDate,
                label: dateFmt.format(startDate),
                onTap: onPickStart,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SalesDateButton(
                title: l10n.expiredDate,
                label: dateFmt.format(expiryDate),
                onTap: onPickExpiry,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SalesDropdownField<String>(
                label: l10n.quotationCurrency,
                value: currencyId,
                items: _menuItems(currencies),
                onChanged: (value) {
                  if (value != null) onCurrency(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SalesFormLabel(l10n.quotationStatus),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? scheme.surfaceContainerLow
                          : const Color(0xFFF4F3FA),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'DRAFT',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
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
        if (showLead) ...[
          const SizedBox(height: 14),
          SalesDropdownField<String>(
            label: l10n.lead,
            value: leadId,
            hint: l10n.selectLead,
            items: _menuItems(leads),
            enabled: !lockLead,
            onChanged: onLead,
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
          valueLabel: _nameForId(salesUsers, salesId),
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

  String? _nameForId(List<QuotationLookupOption> options, String? id) {
    final current = id?.trim() ?? '';
    if (current.isEmpty) return null;
    for (final option in options) {
      if (option.id == current) return option.name;
    }
    return null;
  }

  List<DropdownMenuItem<String>> _menuItems(
    List<QuotationLookupOption> options,
  ) {
    return [
      for (final option in options)
        DropdownMenuItem(
          value: option.id,
          child: Text(option.name, overflow: TextOverflow.ellipsis),
        ),
    ];
  }
}
