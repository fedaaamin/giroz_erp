import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_lookup_create_customer_row.dart';

class QuotationLookupDropdownMenu extends StatelessWidget {
  const QuotationLookupDropdownMenu({
    super.key,
    required this.items,
    required this.selectedId,
    required this.loadingMore,
    required this.scrollController,
    required this.onSelect,
    required this.onNearEnd,
    required this.maxHeight,
    this.search,
    this.createLabel,
    this.onCreate,
  });

  final List<QuotationLookupOption> items;
  final String? selectedId;
  final bool loadingMore;
  final ScrollController scrollController;
  final ValueChanged<QuotationLookupOption> onSelect;
  final VoidCallback onNearEnd;
  final double maxHeight;
  final Widget? search;
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final showCreate = createLabel != null && onCreate != null;

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: maxHeight,
        child: Column(
          children: [
            if (search != null) search!,
            if (showCreate)
              QuotationLookupCreateCustomerRow(
                label: createLabel!,
                onTap: onCreate!,
              ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ListView.builder(
                  controller: scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 8),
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
                    final selected = item.id == selectedId;
                    return ListTile(
                      dense: true,
                      title: Text(
                        item.name,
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
            ),
          ],
        ),
      ),
    );
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    final pulledPastEnd =
        notification is OverscrollNotification && notification.overscroll > 0;
    final atEnd = metrics.extentAfter <= 80 && metrics.pixels > 0;
    final shortPull =
        metrics.maxScrollExtent <= 0 &&
        (notification is ScrollUpdateNotification || pulledPastEnd);
    if (pulledPastEnd || atEnd || shortPull) onNearEnd();
    return false;
  }
}
