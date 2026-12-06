import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';

class QuotationCatalogItemDropdownMenu extends StatelessWidget {
  const QuotationCatalogItemDropdownMenu({
    super.key,
    required this.items,
    required this.selectedItemId,
    this.loading = false,
    required this.loadingMore,
    required this.scrollController,
    required this.onSelect,
    this.search,
  });

  final List<QuotationCatalogItem> items;
  final String? selectedItemId;
  final bool loading;
  final bool loadingMore;
  final ScrollController scrollController;
  final ValueChanged<QuotationCatalogItem> onSelect;
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?search,
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.zero,
                    itemCount: items.length + (loadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }
                      final item = items[index];
                      final selected = item.itemId == selectedItemId;
                      return ListTile(
                        dense: true,
                        title: Text(
                          item.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: selected,
                        selectedColor: scheme.primary,
                        onTap: () => onSelect(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
