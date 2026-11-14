import 'package:flutter/material.dart';

/// Field + list open directly under it (same width), not a flipped popup.
class HrAttendanceFilterDropdownField<T> extends StatefulWidget {
  const HrAttendanceFilterDropdownField({
    super.key,
    required this.decoration,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.clearLabel,
    this.maxMenuHeight,
  });

  final InputDecoration decoration;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final Widget? hint;
  final String? clearLabel;

  /// When set, menu uses fixed height and scrolls inside (e.g. employees).
  final double? maxMenuHeight;

  @override
  State<HrAttendanceFilterDropdownField<T>> createState() =>
      _HrAttendanceFilterDropdownFieldState<T>();
}

class _HrAttendanceFilterDropdownFieldState<T>
    extends State<HrAttendanceFilterDropdownField<T>> {
  bool _isOpen = false;

  void _toggle() => setState(() => _isOpen = !_isOpen);

  void _pick(T? value) {
    widget.onChanged(value);
    setState(() => _isOpen = false);
  }

  Widget? _selectedChild() {
    if (widget.value == null) return null;
    for (final item in widget.items) {
      if (item.value == widget.value) return item.child;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedLabel = _selectedChild();
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.55);
    final fillColor = widget.decoration.fillColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _toggle,
            child: InputDecorator(
              decoration: widget.decoration.copyWith(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: SizedBox(
                height: 48,
                width: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    selectedLabel ??
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          child: widget.hint ?? const SizedBox.shrink(),
                        ),
                    Icon(
                      _isOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_isOpen) ...[
          const SizedBox(height: 4),
          Material(
            color: fillColor ?? scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildMenuList(),
          ),
        ],
      ],
    );
  }

  Widget _buildMenuList() {
    final optionCount =
        widget.items.length + (widget.clearLabel != null ? 1 : 0);
    final contentHeight = optionCount * 48.0;
    final maxHeight = widget.maxMenuHeight;
    final useScroll = maxHeight != null && contentHeight > maxHeight;

    final list = ListView(
      primary: false,
      shrinkWrap: !useScroll,
      padding: EdgeInsets.zero,
      physics: useScroll
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      children: [
        if (widget.clearLabel != null)
          _DropdownOptionTile(
            height: 48,
            label: Text(widget.clearLabel!, overflow: TextOverflow.ellipsis),
            selected: widget.value == null,
            onTap: () => _pick(null),
          ),
        for (final item in widget.items)
          _DropdownOptionTile(
            height: 48,
            label: item.child,
            selected: item.value == widget.value,
            onTap: () => _pick(item.value),
          ),
      ],
    );

    if (!useScroll) return list;

    return SizedBox(
      height: maxHeight,
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) => true,
        child: list,
      ),
    );
  }
}

class _DropdownOptionTile extends StatelessWidget {
  const _DropdownOptionTile({
    required this.height,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final double height;
  final Widget label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        width: double.infinity,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        color: selected ? scheme.inversePrimary : Colors.transparent,
        child: DefaultTextStyle.merge(
          style: TextStyle(fontSize: 14, color: scheme.onSurface),
          child: label,
        ),
      ),
    );
  }
}
