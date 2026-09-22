import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';

class CreateRequestTypeDropdown extends StatelessWidget {
  const CreateRequestTypeDropdown({
    super.key,
    required this.typeId,
    required this.types,
    required this.decoration,
    required this.labelText,
    required this.lockType,
    required this.onChanged,
  });

  final int typeId;
  final List<RequestTypeInfo> types;
  final InputDecoration decoration;
  final String labelText;
  final bool lockType;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      key: ValueKey('create-type-$typeId'),
      initialValue: typeId,
      isExpanded: true,
      decoration: decoration.copyWith(labelText: labelText),
      items: [
        for (final t in types)
          DropdownMenuItem(
            value: t.id,
            child: Text(
              t.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: lockType
          ? null
          : (v) {
              if (v == null) return;
              onChanged(v);
            },
    );
  }
}
