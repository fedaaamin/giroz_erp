import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_menu_panel.dart';

class OrdersAdvancedSearchDropdownOverlay<T> extends StatelessWidget {
  const OrdersAdvancedSearchDropdownOverlay({
    super.key,
    required this.fieldKey,
    required this.items,
    required this.selected,
    required this.fieldHeight,
    required this.onSelect,
    required this.onDismiss,
  });

  final GlobalKey fieldKey;
  final List<DropdownMenuItem<T>> items;
  final T selected;
  final double fieldHeight;
  final ValueChanged<T?> onSelect;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final rect = _fieldRect(context, fieldKey);
    final top = (rect?.bottom ?? 0) + 4;
    final left = rect?.left ?? 0;
    final width = rect?.width ?? 280;
    final maxHeight = _menuMaxHeight(context, top, fieldHeight);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDismiss,
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: width,
          child: OrdersAdvancedSearchMenuPanel<T>(
            items: items,
            selected: selected,
            width: width,
            maxHeight: maxHeight,
            fieldHeight: fieldHeight,
            onSelect: onSelect,
          ),
        ),
      ],
    );
  }
}

Rect? _fieldRect(BuildContext overlayContext, GlobalKey fieldKey) {
  final fieldBox = fieldKey.currentContext?.findRenderObject() as RenderBox?;
  final overlayBox =
      Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
  if (fieldBox == null || !fieldBox.hasSize || overlayBox == null) {
    return null;
  }
  final fieldOrigin = fieldBox.localToGlobal(Offset.zero);
  final overlayOrigin = overlayBox.localToGlobal(Offset.zero);
  return (fieldOrigin - overlayOrigin) & fieldBox.size;
}

double _menuMaxHeight(
  BuildContext overlayContext,
  double top,
  double fieldHeight,
) {
  final overlayBox =
      Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
  final space = (overlayBox?.size.height ?? 320) - top - 12;
  if (space < fieldHeight) return fieldHeight;
  if (space > 320) return 320;
  return space;
}
