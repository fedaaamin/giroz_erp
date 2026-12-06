import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown_menu.dart';

class QuotationCatalogItemDropdownOverlay extends StatelessWidget {
  const QuotationCatalogItemDropdownOverlay({
    super.key,
    required this.layerLink,
    required this.fieldWidth,
    required this.fieldHeight,
    required this.items,
    required this.selectedItemId,
    this.loading = false,
    required this.loadingMore,
    required this.scrollController,
    required this.onSelect,
    required this.onDismiss,
    this.search,
  });

  final LayerLink layerLink;
  final double fieldWidth;
  final double fieldHeight;
  final List<QuotationCatalogItem> items;
  final String? selectedItemId;
  final bool loading;
  final bool loadingMore;
  final ScrollController scrollController;
  final ValueChanged<QuotationCatalogItem> onSelect;
  final VoidCallback onDismiss;
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDismiss,
          ),
        ),
        CompositedTransformFollower(
          link: layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, fieldHeight + 4),
          child: SizedBox(
            width: fieldWidth,
            child: QuotationCatalogItemDropdownMenu(
              items: items,
              selectedItemId: selectedItemId,
              loading: loading,
              loadingMore: loadingMore,
              scrollController: scrollController,
              onSelect: onSelect,
              search: search,
            ),
          ),
        ),
      ],
    );
  }
}
