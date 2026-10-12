import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/textField_style.dart';

class AddLeadDropdownField<T> extends StatelessWidget {
  const AddLeadDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    required this.icon,
    this.hint,
    this.enabled = true,
    this.errorText,
  });

  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;
  final IconData icon;
  final String? hint;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = value != null && items.contains(value) ? value : null;

    return ButtonTheme(
      alignedDropdown: true,
      child: InputDecorator(
        decoration: addLeadFieldDecoration(
          context,
          errorText: errorText,
        ).copyWith(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        isEmpty: selected == null,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: selected,
            isExpanded: true,
            hint: hint == null
                ? null
                : Text(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            icon: Icon(icon, color: scheme.onSurfaceVariant),
            borderRadius: BorderRadius.circular(12),
            selectedItemBuilder: (context) => [
              for (final item in items)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    labelOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            items: [
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    labelOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ),
    );
  }
}