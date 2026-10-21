import 'package:flutter/material.dart';

class OrdersAdvancedSearchMenuRow<T> extends StatelessWidget {
  const OrdersAdvancedSearchMenuRow({
    super.key,
    required this.item,
    required this.selected,
    required this.width,
    required this.fieldHeight,
    required this.onTap,
  });

  final DropdownMenuItem<T> item;
  final bool selected;
  final double width;
  final double fieldHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: fieldHeight,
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
}
