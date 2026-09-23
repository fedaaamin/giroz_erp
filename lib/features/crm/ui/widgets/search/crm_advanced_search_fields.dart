import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class CrmAdvancedSearchFieldLabel extends StatelessWidget {
  const CrmAdvancedSearchFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class CrmAdvancedSearchDateField extends StatelessWidget {
  const CrmAdvancedSearchDateField({
    super.key,
    required this.value,
    required this.hint,
    required this.fieldDeco,
    required this.onTap,
  });

  final String? value;
  final String hint;
  final InputDecoration Function(String hint) fieldDeco;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: fieldDeco(hint).copyWith(
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
        ),
        child: Text(
          value ?? hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: value == null ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class CrmAdvancedSearchSourceDropdown<T> extends StatelessWidget {
  const CrmAdvancedSearchSourceDropdown({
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
        canvasColor:
            isDark ? scheme.surfaceContainerHigh : const Color(0xFFF0F4F8),
        highlightColor: AppColors.secondaryBright,
        focusColor: AppColors.secondaryBright.withValues(alpha: 0.2),
      ),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        dropdownColor:
            isDark ? scheme.surfaceContainerHigh : const Color(0xFFF0F4F8),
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
