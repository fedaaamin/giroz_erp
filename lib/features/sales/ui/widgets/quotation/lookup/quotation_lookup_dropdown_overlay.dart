import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_menu.dart';

class QuotationLookupDropdownOverlay extends StatelessWidget {
  const QuotationLookupDropdownOverlay({
    super.key,
    required this.fieldKey,
    required this.fieldWidth,
    required this.menuMaxHeight,
    required this.useTallestSide,
    required this.items,
    required this.search,
    required this.selectedId,
    required this.loadingMore,
    required this.scrollController,
    required this.onSelect,
    required this.onNearEnd,
    required this.onDismiss,
    this.createLabel,
    this.onCreate,
  });

  final GlobalKey fieldKey;
  final double fieldWidth;
  final double menuMaxHeight;
  final bool useTallestSide;
  final List<QuotationLookupOption> items;
  final Widget? search;
  final String? selectedId;
  final bool loadingMore;
  final ScrollController scrollController;
  final ValueChanged<QuotationLookupOption> onSelect;
  final VoidCallback onNearEnd;
  final VoidCallback onDismiss;
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final rect = _fieldRect(context, fieldKey);
    final overlayHeight = _overlayHeight(context, menuMaxHeight);
    final openAbove = _openAbove(
      rect: rect,
      overlayHeight: overlayHeight,
      useTallestSide: useTallestSide,
    );
    final spot = _menuSpot(
      rect: rect,
      overlayHeight: overlayHeight,
      openAbove: openAbove,
      keyboard: keyboard,
      cap: menuMaxHeight,
    );
    final left = rect?.left ?? 0;
    final width = rect?.width ?? fieldWidth;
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
          top: spot.top,
          bottom: spot.bottom,
          width: width,
          child: QuotationLookupDropdownMenu(
            items: items,
            search: search,
            selectedId: selectedId,
            loadingMore: loadingMore,
            scrollController: scrollController,
            onSelect: onSelect,
            onNearEnd: onNearEnd,
            maxHeight: spot.height,
            createLabel: onCreate == null ? null : createLabel,
            onCreate: onCreate,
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

double _overlayHeight(BuildContext overlayContext, double fallback) {
  final overlayBox =
      Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
  return overlayBox?.size.height ?? fallback;
}

bool _openAbove({
  required Rect? rect,
  required double overlayHeight,
  required bool useTallestSide,
}) {
  if (!useTallestSide || rect == null) return false;
  final below = overlayHeight - rect.bottom - 16;
  final above = rect.top - 16;
  return above > below;
}

({double? top, double? bottom, double height}) _menuSpot({
  required Rect? rect,
  required double overlayHeight,
  required bool openAbove,
  required double keyboard,
  required double cap,
}) {
  final fieldBottom = (rect?.bottom ?? 0) + 4;
  final fieldTop = rect?.top ?? 0;
  if (openAbove) {
    return (
      top: null,
      bottom: overlayHeight - fieldTop + 4,
      height: _fitHeight(fieldTop - 16, cap),
    );
  }
  final visibleBottom = overlayHeight - keyboard;
  final below = visibleBottom - fieldBottom - 8;
  if (keyboard <= 0 || below >= 48) {
    return (top: fieldBottom, bottom: null, height: _fitHeight(below, cap));
  }
  return (
    top: null,
    bottom: keyboard + 8,
    height: _fitHeight(visibleBottom - 16, cap),
  );
}

double _fitHeight(double space, double cap) {
  if (space < 48) return 48;
  if (space > cap) return cap;
  return space;
}
