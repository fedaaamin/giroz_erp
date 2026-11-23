import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/logic/category_unit_equivalent.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CategoryUnitEquivalentHint extends StatefulWidget {
  const CategoryUnitEquivalentHint({
    super.key,
    required this.quantityController,
    required this.hasCategoryBinding,
    required this.selectedUnitId,
    required this.selectedRefRatio,
    required this.categoryUnitMeasureId,
    required this.categoryUnitMeasureName,
    required this.categoryRefRatio,
    required this.isCategoryUnitDiscrete,
  });

  final TextEditingController quantityController;
  final bool hasCategoryBinding;
  final String selectedUnitId;
  final double selectedRefRatio;
  final String categoryUnitMeasureId;
  final String categoryUnitMeasureName;
  final double categoryRefRatio;
  final bool isCategoryUnitDiscrete;

  @override
  State<CategoryUnitEquivalentHint> createState() =>
      _CategoryUnitEquivalentHintState();
}

class _CategoryUnitEquivalentHintState
    extends State<CategoryUnitEquivalentHint> {
  @override
  void initState() {
    super.initState();
    widget.quantityController.addListener(_refresh);
  }

  @override
  void didUpdateWidget(CategoryUnitEquivalentHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quantityController == widget.quantityController) return;
    oldWidget.quantityController.removeListener(_refresh);
    widget.quantityController.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.quantityController.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (!showCategoryUnitHint(
      hasCategoryBinding: widget.hasCategoryBinding,
      selectedUnitId: widget.selectedUnitId,
      categoryUnitId: widget.categoryUnitMeasureId,
    )) {
      return const SizedBox.shrink();
    }
    final quantity =
        double.tryParse(widget.quantityController.text.trim()) ?? 0;
    final equivalent = hintCategoryQuantity(
      quantity: quantity,
      isCategoryUnitDiscrete: widget.isCategoryUnitDiscrete,
      unitRefRatio: widget.selectedRefRatio,
      categoryRefRatio: widget.categoryRefRatio,
    );
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        l10n.categoryUnitEquivalent(
          formatSalesQuantity(equivalent),
          widget.categoryUnitMeasureName,
        ),
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
