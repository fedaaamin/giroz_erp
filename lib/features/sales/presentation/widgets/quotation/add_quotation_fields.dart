import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_date_button.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddQuotationFields extends StatelessWidget {
  const AddQuotationFields({
    super.key,
    required this.startDate,
    required this.expiryDate,
    required this.currency,
    required this.status,
    required this.customer,
    required this.lead,
    required this.associatedBy,
    required this.paymentTerm,
    required this.customerOptions,
    required this.userOptions,
    required this.onPickStart,
    required this.onPickExpiry,
    required this.onCurrency,
    required this.onStatus,
    required this.onCustomer,
    required this.onLead,
    required this.onAssociatedBy,
    required this.onPaymentTerm,
  });

  final DateTime startDate;
  final DateTime expiryDate;
  final String currency;
  final String status;
  final String? customer;
  final String? lead;
  final String? associatedBy;
  final String? paymentTerm;
  final List<String> customerOptions;
  final List<String> userOptions;
  final VoidCallback onPickStart;
  final VoidCallback onPickExpiry;
  final ValueChanged<String> onCurrency;
  final ValueChanged<String> onStatus;
  final ValueChanged<String?> onCustomer;
  final ValueChanged<String?> onLead;
  final ValueChanged<String?> onAssociatedBy;
  final ValueChanged<String?> onPaymentTerm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();
    final leadOptions = <String>{
      if (lead != null && lead!.trim().isNotEmpty) lead!.trim(),
      ...customerOptions,
    };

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
                value: currency,
                items: QuotationsCubit.currencies
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onCurrency(v);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SalesDropdownField<String>(
                label: l10n.quotationStatus,
                value: status,
                items: QuotationsCubit.statuses
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onStatus(v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.customerName,
          value: customer,
          hint: l10n.selectCustomer,
          items: customerOptions
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onCustomer,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.lead,
          value: lead,
          hint: l10n.selectLead,
          items: leadOptions
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onLead,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.associatedBy,
          value: associatedBy,
          hint: l10n.selectUser,
          items: userOptions
              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
              .toList(),
          onChanged: onAssociatedBy,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String>(
          label: l10n.paymentTerms,
          value: paymentTerm,
          hint: l10n.paymentTerms,
          items: QuotationsCubit.paymentTerms
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: onPaymentTerm,
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.paymentMethod),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : const Color(0xFFF4F3FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.userLacksPaymentMethod,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
