// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_create_customer_label.dart';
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
    this.createLabel,
    this.onCreate,
  });

  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;
  final IconData icon;
  final String? hint;
  final bool enabled;
  final String? errorText;
  final String? createLabel;
  final VoidCallback? onCreate;

  static const createCustomerValue = '\u0000create-customer';

  bool get _showCreate =>
      onCreate != null && createLabel != null && T == String;

  List<T> _menuValues() {
    if (!_showCreate) return items;
    return <T>[AddLeadDropdownField.createCustomerValue as T, ...items];
  }

  bool _isCreate(T item) =>
      _showCreate && item == AddLeadDropdownField.createCustomerValue;

  String _label(T item) => _isCreate(item) ? createLabel! : labelOf(item);

  void _handleChange(T? next) {
    if (next != null && _isCreate(next)) {
      onCreate!.call();
      return;
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final menuValues = _menuValues();
    final selected = value != null && items.contains(value) ? value : null;

    return ButtonTheme(
      alignedDropdown: true,
      child: InputDecorator(
        decoration: addLeadFieldDecoration(context, errorText: errorText)
            .copyWith(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
            ),
        isEmpty: selected == null,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: selected,
            isExpanded: true,
            hint: _hint(scheme),
            icon: Icon(icon, color: scheme.onSurfaceVariant),
            borderRadius: BorderRadius.circular(12),
            selectedItemBuilder: (context) => [
              for (final item in menuValues) _selectedLabel(item),
            ],
            items: [for (final item in menuValues) _menuItem(item)],
            onChanged: enabled ? _handleChange : null,
          ),
        ),
      ),
    );
  }

  Widget? _hint(ColorScheme scheme) {
    if (hint == null) return null;
    return Text(
      hint!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: scheme.onSurfaceVariant),
    );
  }

  Widget _selectedLabel(T item) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(_label(item), maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  DropdownMenuItem<T> _menuItem(T item) {
    return DropdownMenuItem<T>(
      value: item,
      child: _isCreate(item)
          ? AddLeadCreateCustomerLabel(label: createLabel!)
          : Text(_label(item), maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
