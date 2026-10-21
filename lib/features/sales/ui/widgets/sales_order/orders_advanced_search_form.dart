import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrdersAdvancedSearchForm extends StatelessWidget {
  const OrdersAdvancedSearchForm({
    super.key,
    required this.salesPersons,
    required this.statuses,
    required this.salesRep,
    required this.status,
    required this.queryCtrl,
    required this.onSalesRep,
    required this.onStatus,
    required this.onApply,
    required this.onReset,
  });

  final List<QuotationLookupOption> salesPersons;
  final List<QuotationLookupOption> statuses;
  final String? salesRep;
  final String? status;
  final TextEditingController queryCtrl;
  final ValueChanged<String?> onSalesRep;
  final ValueChanged<String?> onStatus;
  final VoidCallback onApply;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OrdersAdvancedSearchDropdown<String?>(
          value: salesRep,
          hint: l10n.allSalesRepresentatives,
          items: _nameItems(
            salesPersons,
            l10n.allSalesRepresentatives,
            salesRep,
          ),
          onChanged: onSalesRep,
        ),
        const SizedBox(height: 12),
        OrdersAdvancedSearchDropdown<String?>(
          value: status,
          hint: l10n.allStatuses,
          items: _nameItems(statuses, l10n.allStatuses, status),
          onChanged: onStatus,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: TextField(
            controller: queryCtrl,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
            hintText: l10n.searchCustomerOrId,
            filled: true,
            fillColor: isDark ? scheme.surface : Colors.white,
            isDense: true,
            constraints: const BoxConstraints(minHeight: 56),
            suffixIcon: Icon(
              Icons.search_rounded,
              color: scheme.outline,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.secondary,
                width: 1.6,
              ),
            ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onApply,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.crmApplyFilters,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onReset,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.reset,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: MediaQuery.paddingOf(context).bottom > 0 ? 8 : 16,
        ),
      ],
    );
  }
}

List<DropdownMenuItem<String?>> _nameItems(
  List<QuotationLookupOption> options,
  String allLabel,
  String? selected,
) {
  final names = <String>[];
  final seen = <String>{};
  void addName(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || !seen.add(trimmed)) return;
    names.add(trimmed);
  }

  addName(selected);
  for (final option in options) {
    addName(option.name);
  }

  return [
    DropdownMenuItem(value: null, child: Text(allLabel)),
    for (final name in names)
      DropdownMenuItem(value: name, child: Text(name)),
  ];
}
