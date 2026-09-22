import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:intl/intl.dart';

/// Form field resolution, controllers, validation, payload for create sheet.
class CreateRequestSheetFormOps {
  const CreateRequestSheetFormOps._();

  static const _detailsField = RequestTypeField(
    fieldName: 'Request Details',
    propertyName: 'RequestDetails',
    dataType: RequestFieldDataType.text,
    isVisible: true,
    isRequired: true,
  );

  static List<RequestTypeField> formFieldsFor(RequestTypeInfo selected) {
    final fields = List<RequestTypeField>.from(selected.visibleFields);
    final hasDetails = fields.any(
      (f) => f.propertyName.toLowerCase() == 'requestdetails',
    );
    if (!hasDetails) fields.insert(0, _detailsField);
    return fields;
  }

  static void ensureControllers({
    required List<RequestTypeField> fields,
    required Map<String, TextEditingController> textCtrls,
    required Map<String, DateTime?> dates,
    required Map<String, PlatformFile?> files,
  }) {
    for (final f in fields) {
      if (f.dataType == RequestFieldDataType.text ||
          f.dataType == RequestFieldDataType.number) {
        textCtrls.putIfAbsent(f.propertyName, TextEditingController.new);
      }
      if (f.dataType == RequestFieldDataType.date) {
        dates.putIfAbsent(f.propertyName, () => null);
      }
      if (f.dataType == RequestFieldDataType.file) {
        files.putIfAbsent(f.propertyName, () => null);
      }
    }
  }

  static void applyInitialValues({
    required Map<String, String> values,
    required Map<String, TextEditingController> textCtrls,
    required Map<String, DateTime?> dates,
  }) {
    if (values.isEmpty) return;
    for (final e in values.entries) {
      final key = e.key;
      final raw = e.value.trim();
      if (raw.isEmpty) continue;
      final ctrl = textCtrls[key];
      if (ctrl != null) {
        ctrl.text = raw;
        continue;
      }
      final d = DateTime.tryParse(raw);
      if (d != null && dates.containsKey(key)) {
        dates[key] = d;
      }
    }
  }

  static String? validate({
    required List<RequestTypeField> formFields,
    required Map<String, TextEditingController> textCtrls,
    required Map<String, DateTime?> dates,
    required Map<String, PlatformFile?> files,
  }) {
    for (final f in formFields) {
      final label = f.fieldName.isEmpty ? f.propertyName : f.fieldName;
      switch (f.dataType) {
        case RequestFieldDataType.text:
          final v = textCtrls[f.propertyName]?.text.trim() ?? '';
          if (f.isRequired && v.isEmpty) return '$label required';
          if (v.isNotEmpty && f.pattern != null && f.pattern!.isNotEmpty) {
            try {
              if (!RegExp(f.pattern!).hasMatch(v)) {
                return '$label invalid format';
              }
            } catch (_) {}
          }
        case RequestFieldDataType.number:
          final raw = textCtrls[f.propertyName]?.text.trim() ?? '';
          if (f.isRequired && raw.isEmpty) return '$label required';
          if (raw.isEmpty) break;
          final n = num.tryParse(raw);
          if (n == null) return '$label must be number';
          final min = f.minValue == null ? null : num.tryParse(f.minValue!);
          final max = f.maxValue == null ? null : num.tryParse(f.maxValue!);
          if (min != null && n < min) return '$label min $min';
          if (max != null && n > max) return '$label max $max';
        case RequestFieldDataType.date:
          final d = dates[f.propertyName];
          if (f.isRequired && d == null) return '$label required';
        case RequestFieldDataType.file:
          final file = files[f.propertyName];
          if (f.isRequired && file == null) return '$label required';
        case RequestFieldDataType.unknown:
          break;
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>> buildFields({
    required List<RequestTypeField> formFields,
    required Map<String, TextEditingController> textCtrls,
    required Map<String, DateTime?> dates,
    required Map<String, PlatformFile?> files,
  }) async {
    final fields = <String, dynamic>{};
    for (final f in formFields) {
      switch (f.dataType) {
        case RequestFieldDataType.text:
          final v = textCtrls[f.propertyName]?.text.trim() ?? '';
          if (v.isNotEmpty || f.isRequired) fields[f.propertyName] = v;
        case RequestFieldDataType.number:
          final raw = textCtrls[f.propertyName]?.text.trim() ?? '';
          if (raw.isEmpty) break;
          final n = num.tryParse(raw);
          if (n == null) break;
          fields[f.propertyName] = n % 1 == 0 ? n.toInt() : n.toDouble();
        case RequestFieldDataType.date:
          final d = dates[f.propertyName];
          if (d == null) break;
          fields[f.propertyName] = DateFormat('yyyy-MM-dd').format(d);
        case RequestFieldDataType.file:
          final file = files[f.propertyName];
          if (file == null) break;
          final bytes = await file.readAsBytes();
          fields[f.propertyName] = MultipartFile.fromBytes(
            bytes,
            filename: file.name,
          );
        case RequestFieldDataType.unknown:
          break;
      }
    }
    return fields;
  }
}
