import 'package:flutter/material.dart';

class HrDropdownOptionTile extends StatelessWidget {
  const HrDropdownOptionTile({
    super.key,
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
