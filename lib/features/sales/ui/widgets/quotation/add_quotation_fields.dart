import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_date_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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
    required this.paymentMethodId,
    required this.currencies,
    required this.customers,
    required this.leads,
    required this.salesUsers,
    required this.paymentTerms,
    required this.paymentMethods,
    required this.lockLead,
    required this.onPickStart,
    required this.onPickExpiry,
    required this.onCurrency,
    required this.onCustomer,
    required this.onLead,
    required this.onSalesUser,
    required this.onPaymentTerm,
    required this.onPaymentMethod,
  });

  final DateTime startDate;
  final DateTime expiryDate;
  final String? currencyId;
  final String? customerId;
  final String? leadId;
  final String? salesId;
  final String? paymentTermId;
  final String? paymentMethodId;
  final List<QuotationLookupOption> currencies;
  final List<QuotationLookupOption> customers;
  final List<QuotationLookupOption> leads;
  final List<QuotationLookupOption> salesUsers;
  final List<QuotationLookupOption> paymentTerms;
  final List<QuotationLookupOption> paymentMethods;
  final bool lockLead;
  final VoidCallback onPickStart;
  final VoidCallback onPickExpiry;
  final ValueChanged<String> onCurrency;
  final ValueChanged<String?> onCustomer;
  final ValueChanged<String?> onLead;
  final ValueChanged<String?> onSalesUser;
  final ValueChanged<String?> onPaymentTerm;
  final ValueChanged<String?> onPaymentMethod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();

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
        SalesDropdownField<String>(
          label: l10n.customerName,
          value: customerId,
          hint: l10n.selectCustomer,
          items: _menuItems(customers),
          onChanged: onCustomer,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.lead,
          value: leadId,
          hint: l10n.selectLead,
          items: _menuItems(leads),
          enabled: !lockLead,
          onChanged: onLead,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          key: ValueKey(
            'associated_${salesId}_${salesUsers.length}',
          ),
          label: l10n.associatedBy,
          value: salesId,
          hint: l10n.selectUser,
          items: _menuItems(salesUsers),
          onChanged: onSalesUser,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          key: ValueKey(
            'payment_term_${paymentTermId}_${paymentTerms.length}',
          ),
          label: l10n.paymentTerms,
          value: paymentTermId,
          hint: l10n.paymentTerms,
          items: _menuItems(paymentTerms),
          onChanged: onPaymentTerm,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.paymentMethod,
          value: paymentMethodId,
          hint: l10n.paymentMethod,
          items: _menuItems(paymentMethods),
          enabled: false,
          onChanged: onPaymentMethod,
        ),
      ],
    );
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
