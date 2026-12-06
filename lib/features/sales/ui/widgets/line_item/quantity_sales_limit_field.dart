import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_sales_limit_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/line_item/line_item_input_deco.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Quantity [TextField] with red border + hint when outside sales min/max.
class QuantitySalesLimitField extends StatelessWidget {
  const QuantitySalesLimitField({
    super.key,
    required this.controller,
    required this.onEditingComplete,
    this.onChanged,
    this.label,
    this.minSalesLimit,
    this.maxSalesLimit,
    this.useLineItemDecoration = false,
  });

  final TextEditingController controller;
  final VoidCallback onEditingComplete;
  final ValueChanged<String>? onChanged;
  final String? label;
  final double? minSalesLimit;
  final double? maxSalesLimit;
  final bool useLineItemDecoration;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildField(context),
    );
  }

  Widget _buildField(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final outside = isQuantityOutsideSalesLimit(
      rawQuantity: controller.text,
      minSalesLimit: minSalesLimit,
      maxSalesLimit: maxSalesLimit,
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.error, width: 1.6),
    );
    final base = useLineItemDecoration
        ? lineItemInputDeco(context)
        : InputDecoration(labelText: label);
    final errorText = outside
        ? quantitySalesLimitMessage(
            l10n: AppLocalizations.of(context),
            minSalesLimit: minSalesLimit,
            maxSalesLimit: maxSalesLimit,
          )
        : null;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onTapOutside: (_) => onEditingComplete(),
      decoration: outside
          ? base.copyWith(
              errorText: errorText,
              enabledBorder: errorBorder,
              focusedBorder: errorBorder,
              border: errorBorder,
              errorBorder: errorBorder,
              focusedErrorBorder: errorBorder,
            )
          : base,
    );
  }
}
