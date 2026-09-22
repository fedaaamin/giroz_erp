import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_dynamic_field.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_type_dropdown.dart';
import 'package:intl/intl.dart';

class CreateRequestSheetBody extends StatelessWidget {
  const CreateRequestSheetBody({
    super.key,
    required this.title,
    required this.typeId,
    required this.types,
    required this.lockType,
    required this.fieldDecoration,
    required this.formFields,
    required this.dateFormat,
    required this.textControllers,
    required this.dates,
    required this.files,
    required this.requestTypeLabel,
    required this.selectDateLabel,
    required this.submitLabel,
    required this.onTypeChanged,
    required this.onSubmit,
    required this.onPickDate,
    required this.onPickFile,
  });

  final String title;
  final int typeId;
  final List<RequestTypeInfo> types;
  final bool lockType;
  final InputDecoration fieldDecoration;
  final List<RequestTypeField> formFields;
  final DateFormat dateFormat;
  final Map<String, TextEditingController> textControllers;
  final Map<String, DateTime?> dates;
  final Map<String, PlatformFile?> files;
  final String requestTypeLabel;
  final String selectDateLabel;
  final String submitLabel;
  final ValueChanged<int> onTypeChanged;
  final VoidCallback onSubmit;
  final void Function(RequestTypeField field) onPickDate;
  final void Function(RequestTypeField field) onPickFile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: Material(
          color: isDark ? scheme.surface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CreateRequestTypeDropdown(
                    typeId: typeId,
                    types: types,
                    decoration: fieldDecoration,
                    labelText: requestTypeLabel,
                    lockType: lockType,
                    onChanged: onTypeChanged,
                  ),
                  const SizedBox(height: 12),
                  for (final f in formFields) ...[
                    CreateRequestDynamicField(
                      field: f,
                      decoration: fieldDecoration,
                      dateFormat: dateFormat,
                      textController: textControllers[f.propertyName],
                      date: dates[f.propertyName],
                      file: files[f.propertyName],
                      datePlaceholder: selectDateLabel,
                      onPickDate: () => onPickDate(f),
                      onPickFile: () => onPickFile(f),
                    ),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: onSubmit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(submitLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
