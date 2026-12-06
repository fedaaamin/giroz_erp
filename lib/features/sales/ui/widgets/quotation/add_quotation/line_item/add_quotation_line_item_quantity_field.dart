import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_sales_limit_field.dart';

class AddQuotationLineItemQuantityField extends StatelessWidget {
  const AddQuotationLineItemQuantityField({
    super.key,
    required this.label,
    required this.controller,
    required this.onEditingComplete,
    this.minSalesLimit,
    this.maxSalesLimit,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onEditingComplete;
  final double? minSalesLimit;
  final double? maxSalesLimit;

  @override
  Widget build(BuildContext context) {
    return QuantitySalesLimitField(
      label: label,
      controller: controller,
      onEditingComplete: onEditingComplete,
      minSalesLimit: minSalesLimit,
      maxSalesLimit: maxSalesLimit,
    );
  }
}
