import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/orders_advanced_search_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrdersAdvancedSearchForm extends StatelessWidget {
  const OrdersAdvancedSearchForm({
    super.key,
    required this.salesRep,
    required this.status,
    required this.queryCtrl,
    required this.onSalesRep,
    required this.onStatus,
    required this.onApply,
    required this.onReset,
  });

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
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.allSalesRepresentatives),
            ),
            ...OrdersCubit.salesReps.map(
              (e) => DropdownMenuItem(value: e, child: Text(e)),
            ),
          ],
          onChanged: onSalesRep,
        ),
        const SizedBox(height: 12),
        OrdersAdvancedSearchDropdown<String?>(
          value: status,
          hint: l10n.allStatuses,
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.allStatuses),
            ),
            ...OrdersCubit.statuses.map(
              (e) => DropdownMenuItem(value: e, child: Text(e)),
            ),
          ],
          onChanged: onStatus,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: queryCtrl,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchCustomerOrId,
            filled: true,
            fillColor: isDark ? scheme.surface : Colors.white,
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
