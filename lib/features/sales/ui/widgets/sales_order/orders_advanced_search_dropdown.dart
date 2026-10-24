import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_dropdown_overlay.dart';

class OrdersAdvancedSearchDropdown<T> extends StatefulWidget {
  const OrdersAdvancedSearchDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.decoration,
  });

  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final InputDecoration? decoration;

  @override
  State<OrdersAdvancedSearchDropdown<T>> createState() =>
      _OrdersAdvancedSearchDropdownState<T>();
}

class _OrdersAdvancedSearchDropdownState<T>
    extends State<OrdersAdvancedSearchDropdown<T>> {
  static const double _fieldHeight = 56;

  final GlobalKey _fieldKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  bool _open = false;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _toggle() {
    if (_open) {
      _removeOverlay();
      setState(() {});
      return;
    }
    _open = true;
    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => OrdersAdvancedSearchDropdownOverlay<T>(
        fieldKey: _fieldKey,
        items: widget.items,
        selected: widget.value,
        fieldHeight: _fieldHeight,
        onSelect: _select,
        onDismiss: () {
          _removeOverlay();
          if (mounted) setState(() {});
        },
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {});
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _open = false;
  }

  void _select(T? value) {
    widget.onChanged(value);
    _removeOverlay();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final field = widget.decoration ?? _fieldDecoration(context);
    return InkWell(
      key: _fieldKey,
      onTap: _toggle,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: _fieldHeight,
        width: double.infinity,
        child: InputDecorator(
          isEmpty: _selectedChild() == null,
          decoration: field.copyWith(
            suffixIcon: Icon(
              _open
                  ? Icons.arrow_drop_up_rounded
                  : Icons.arrow_drop_down_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
          child:
              _selectedChild() ??
              Text(
                widget.hint,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
        ),
      ),
    );
  }

  Widget? _selectedChild() {
    for (final item in widget.items) {
      if (item.value == widget.value) return item.child;
    }
    return null;
  }

  InputDecoration _fieldDecoration(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      filled: true,
      fillColor: isDark ? scheme.surface : Colors.white,
      isDense: true,
      constraints: const BoxConstraints(minHeight: 56),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: const BorderSide(color: AppColors.secondary, width: 1.6),
      ),
    );
  }
}
