import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_date_field.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_file_field.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_number_field.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_text_field.dart';
import 'package:intl/intl.dart';

class CreateRequestDynamicField extends StatelessWidget {
  const CreateRequestDynamicField({
    super.key,
    required this.field,
    required this.decoration,
    required this.dateFormat,
    required this.textController,
    required this.date,
    required this.file,
    required this.datePlaceholder,
    required this.onPickDate,
    required this.onPickFile,
  });

  final RequestTypeField field;
  final InputDecoration decoration;
  final DateFormat dateFormat;
  final TextEditingController? textController;
  final DateTime? date;
  final PlatformFile? file;
  final String datePlaceholder;
  final VoidCallback onPickDate;
  final VoidCallback onPickFile;

  @override
  Widget build(BuildContext context) {
    final label =
        field.fieldName.isEmpty ? field.propertyName : field.fieldName;
    final labelText = '${label}${field.isRequired ? ' *' : ''}';
    final scheme = Theme.of(context).colorScheme;

    switch (field.dataType) {
      case RequestFieldDataType.text:
        return CreateRequestTextField(
          field: field,
          controller: textController!,
          decoration: decoration,
          labelText: labelText,
        );
      case RequestFieldDataType.number:
        return CreateRequestNumberField(
          controller: textController!,
          decoration: decoration,
          labelText: labelText,
        );
      case RequestFieldDataType.date:
        return CreateRequestDateField(
          decoration: decoration,
          labelText: labelText,
          displayText: date == null ? datePlaceholder : dateFormat.format(date!),
          onTap: onPickDate,
        );
      case RequestFieldDataType.file:
        return CreateRequestFileField(
          labelText: labelText,
          fileName: file?.name,
          onPressed: onPickFile,
          foregroundColor: scheme.onSurface,
        );
      case RequestFieldDataType.unknown:
        return const SizedBox.shrink();
    }
  }
}
