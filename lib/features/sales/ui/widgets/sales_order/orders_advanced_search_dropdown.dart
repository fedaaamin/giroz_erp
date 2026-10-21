import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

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
    _overlayEntry = OverlayEntry(builder: _buildOverlay);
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

  Widget _buildOverlay(BuildContext overlayContext) {
    final rect = _fieldRect(overlayContext);
    final top = (rect?.bottom ?? 0) + 4;
    final left = rect?.left ?? 0;
    final width = rect?.width ?? 280;
    final maxHeight = _menuMaxHeight(overlayContext, top);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _removeOverlay();
              if (mounted) setState(() {});
            },
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: width,
          child: _menuPanel(width, maxHeight),
        ),
      ],
    );
  }

  Widget _menuPanel(double width, double maxHeight) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      color: scheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight, minWidth: width),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final item in widget.items) _menuRow(item, width, scheme),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(DropdownMenuItem<T> item, double width, ColorScheme scheme) {
    final selected = item.value == widget.value;
    return InkWell(
      onTap: () => _select(item.value),
      child: SizedBox(
        height: _fieldHeight,
        width: width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconTheme(
              data: IconThemeData(
                color: selected ? scheme.primary : scheme.onSurface,
              ),
              child: DefaultTextStyle(
                style: TextStyle(
                  color: selected ? scheme.primary : scheme.onSurface,
                  fontSize: 16,
                ),
                child: item.child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Rect? _fieldRect(BuildContext overlayContext) {
    final fieldBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
    if (fieldBox == null || !fieldBox.hasSize || overlayBox == null) {
      return null;
    }
    final fieldOrigin = fieldBox.localToGlobal(Offset.zero);
    final overlayOrigin = overlayBox.localToGlobal(Offset.zero);
    return (fieldOrigin - overlayOrigin) & fieldBox.size;
  }

  double _menuMaxHeight(BuildContext overlayContext, double top) {
    final overlayBox =
        Overlay.of(overlayContext).context.findRenderObject() as RenderBox?;
    final space = (overlayBox?.size.height ?? 320) - top - 12;
    if (space < _fieldHeight) return _fieldHeight;
    if (space > 320) return 320;
    return space;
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
