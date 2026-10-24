import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';

class QuotationLookupDropdownField extends StatelessWidget {
  const QuotationLookupDropdownField({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.valueLabel,
    required this.selectedId,
    required this.items,
    required this.open,
    required this.enabled,
    required this.onTap,
  });

  final GlobalKey fieldKey;
  final String label;
  final String hint;
  final String? valueLabel;
  final String? selectedId;
  final List<QuotationLookupOption> items;
  final bool open;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = _fieldLabel(
      valueLabel: valueLabel,
      selectedId: selectedId,
      items: items,
    );
    final hasValue = shown != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(label),
        InkWell(
          key: fieldKey,
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: salesFieldDecoration(context).copyWith(
              suffixIcon: Icon(
                open
                    ? Icons.arrow_drop_up_rounded
                    : Icons.arrow_drop_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: Text(
              hasValue ? shown : hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String? _fieldLabel({
  required String? valueLabel,
  required String? selectedId,
  required List<QuotationLookupOption> items,
}) {
  final label = valueLabel?.trim() ?? '';
  if (label.isNotEmpty) return label;
  final id = selectedId?.trim() ?? '';
  if (id.isEmpty) return null;
  for (final item in items) {
    if (item.id != id) continue;
    final name = item.name.trim();
    if (name.isNotEmpty) return name;
  }
  return null;
}
