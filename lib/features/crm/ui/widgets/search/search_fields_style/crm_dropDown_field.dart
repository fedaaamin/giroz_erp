// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class CrmSearchSourceDropdown<T> extends StatelessWidget {
  const CrmSearchSourceDropdown({
    super.key,
    required this.value,
    required this.decoration,
    required this.hint,
    required this.items,
    required this.onChanged,
    required this.scheme,
    required this.isDark,
  });

  final T? value;
  final InputDecoration decoration;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        canvasColor: isDark
            ? scheme.surfaceContainerHigh
            : const Color(0xFFF0F4F8),
        highlightColor: AppColors.secondaryBright,
        focusColor: AppColors.secondaryBright.withValues(alpha: 0.2),
      ),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        dropdownColor: isDark
            ? scheme.surfaceContainerHigh
            : const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(12),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: scheme.onSurfaceVariant,
        ),
        decoration: decoration,
        hint: Text(
          hint,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
