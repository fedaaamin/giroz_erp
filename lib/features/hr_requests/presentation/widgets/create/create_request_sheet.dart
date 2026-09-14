import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Result of create-request sheet: type id + multipart field map.
class CreateRequestDraft {
  const CreateRequestDraft({
    required this.requestTypeId,
    required this.fields,
  });

  final int requestTypeId;
  final Map<String, dynamic> fields;
}

Future<CreateRequestDraft?> showCreateRequestSheet({
  required BuildContext context,
  required List<RequestTypeInfo> types,
  required InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco,
  int? initialTypeId,
  Map<String, String>? initialValues,
  bool lockType = false,
  String? title,
}) {
  return showModalBottomSheet<CreateRequestDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => _CreateRequestSheet(
      types: types,
      fieldDeco: fieldDeco,
      initialTypeId: initialTypeId,
      initialValues: initialValues ?? const {},
      lockType: lockType,
      title: title,
    ),
  );
}

class _CreateRequestSheet extends StatefulWidget {
  const _CreateRequestSheet({
    required this.types,
    required this.fieldDeco,
    this.initialTypeId,
    this.initialValues = const {},
    this.lockType = false,
    this.title,
  });

  final List<RequestTypeInfo> types;
  final InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco;
  final int? initialTypeId;
  final Map<String, String> initialValues;
  final bool lockType;
  final String? title;

  @override
  State<_CreateRequestSheet> createState() => _CreateRequestSheetState();
}

class _CreateRequestSheetState extends State<_CreateRequestSheet> {
  late int _typeId;
  final Map<String, TextEditingController> _textCtrls = {};
  final Map<String, DateTime?> _dates = {};
  final Map<String, PlatformFile?> _files = {};

  RequestTypeInfo get _selected =>
      widget.types.firstWhere((t) => t.id == _typeId, orElse: () => widget.types.first);

  /// API always requires `RequestDetails` ([Required]) even if type Fields omit it.
  static const _detailsField = RequestTypeField(
    fieldName: 'Request Details',
    propertyName: 'RequestDetails',
    dataType: RequestFieldDataType.text,
    isVisible: true,
    isRequired: true,
  );

  List<RequestTypeField> get _formFields {
    final fields = List<RequestTypeField>.from(_selected.visibleFields);
    final hasDetails = fields.any(
      (f) => f.propertyName.toLowerCase() == 'requestdetails',
    );
    if (!hasDetails) fields.insert(0, _detailsField);
    return fields;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTypeId;
    _typeId = (initial != null && widget.types.any((t) => t.id == initial))
        ? initial
        : widget.types.first.id;
    _ensureControllers(_formFields);
    _applyInitialValues();
  }

  void _applyInitialValues() {
    final values = widget.initialValues;
    if (values.isEmpty) return;
    for (final e in values.entries) {
      final key = e.key;
      final raw = e.value.trim();
      if (raw.isEmpty) continue;
      final ctrl = _textCtrls[key];
      if (ctrl != null) {
        ctrl.text = raw;
        continue;
      }
      final d = DateTime.tryParse(raw);
      if (d != null && _dates.containsKey(key)) {
        _dates[key] = d;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _ensureControllers(List<RequestTypeField> fields) {
    for (final f in fields) {
      if (f.dataType == RequestFieldDataType.text ||
          f.dataType == RequestFieldDataType.number) {
        _textCtrls.putIfAbsent(f.propertyName, TextEditingController.new);
      }
      if (f.dataType == RequestFieldDataType.date) {
        _dates.putIfAbsent(f.propertyName, () => null);
      }
      if (f.dataType == RequestFieldDataType.file) {
        _files.putIfAbsent(f.propertyName, () => null);
      }
    }
  }

  void _onTypeChanged(int id) {
    setState(() {
      _typeId = id;
      _ensureControllers(_formFields);
    });
  }

  String? _validate() {
    for (final f in _formFields) {
      final label = f.fieldName.isEmpty ? f.propertyName : f.fieldName;
      switch (f.dataType) {
        case RequestFieldDataType.text:
          final v = _textCtrls[f.propertyName]?.text.trim() ?? '';
          if (f.isRequired && v.isEmpty) return '$label required';
          if (v.isNotEmpty && f.pattern != null && f.pattern!.isNotEmpty) {
            try {
              if (!RegExp(f.pattern!).hasMatch(v)) {
                return '$label invalid format';
              }
            } catch (_) {}
          }
        case RequestFieldDataType.number:
          final raw = _textCtrls[f.propertyName]?.text.trim() ?? '';
          if (f.isRequired && raw.isEmpty) return '$label required';
          if (raw.isEmpty) break;
          final n = num.tryParse(raw);
          if (n == null) return '$label must be number';
          final min = f.minValue == null ? null : num.tryParse(f.minValue!);
          final max = f.maxValue == null ? null : num.tryParse(f.maxValue!);
          if (min != null && n < min) return '$label min $min';
          if (max != null && n > max) return '$label max $max';
        case RequestFieldDataType.date:
          final d = _dates[f.propertyName];
          if (f.isRequired && d == null) return '$label required';
        case RequestFieldDataType.file:
          final file = _files[f.propertyName];
          if (f.isRequired && file == null) return '$label required';
        case RequestFieldDataType.unknown:
          break;
      }
    }
    return null;
  }

  Future<void> _submit() async {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    final fields = <String, dynamic>{};
    for (final f in _formFields) {
      switch (f.dataType) {
        case RequestFieldDataType.text:
          final v = _textCtrls[f.propertyName]?.text.trim() ?? '';
          if (v.isNotEmpty || f.isRequired) fields[f.propertyName] = v;
        case RequestFieldDataType.number:
          final raw = _textCtrls[f.propertyName]?.text.trim() ?? '';
          if (raw.isEmpty) break;
          final n = num.tryParse(raw);
          if (n == null) break;
          fields[f.propertyName] =
              n % 1 == 0 ? n.toInt() : n.toDouble();
        case RequestFieldDataType.date:
          final d = _dates[f.propertyName];
          if (d == null) break;
          fields[f.propertyName] = DateFormat('yyyy-MM-dd').format(d);
        case RequestFieldDataType.file:
          final file = _files[f.propertyName];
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

    if (!mounted) return;
    Navigator.pop(
      context,
      CreateRequestDraft(requestTypeId: _typeId, fields: fields),
    );
  }

  Future<void> _pickDate(RequestTypeField field) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dates[field.propertyName] ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() => _dates[field.propertyName] = picked);
  }

  Future<void> _pickFile(RequestTypeField field) async {
    final file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return;
    setState(() => _files[field.propertyName] = file);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final deco = widget.fieldDeco(scheme, isDark);
    final visible = _formFields;
    final dateFmt = DateFormat('yyyy-MM-dd');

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
                    widget.title ?? l10n.newRequest,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    key: ValueKey('create-type-$_typeId'),
                    initialValue: _typeId,
                    isExpanded: true,
                    decoration: deco.copyWith(labelText: l10n.requestType),
                    items: [
                      for (final t in widget.types)
                        DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            t.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: widget.lockType
                        ? null
                        : (v) {
                            if (v == null) return;
                            _onTypeChanged(v);
                          },
                  ),
                  const SizedBox(height: 12),
                  for (final f in visible) ...[
                    _buildField(f, deco, dateFmt, scheme),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(l10n.submitRequest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    RequestTypeField field,
    InputDecoration deco,
    DateFormat dateFmt,
    ColorScheme scheme,
  ) {
    final label = field.fieldName.isEmpty ? field.propertyName : field.fieldName;
    final requiredMark = field.isRequired ? ' *' : '';

    switch (field.dataType) {
      case RequestFieldDataType.text:
        return TextField(
          controller: _textCtrls[field.propertyName],
          maxLines: field.propertyName.toLowerCase().contains('detail') ||
                  field.propertyName.toLowerCase().contains('reason') ||
                  field.propertyName.toLowerCase().contains('description')
              ? 3
              : 1,
          decoration: deco.copyWith(labelText: '$label$requiredMark'),
        );
      case RequestFieldDataType.number:
        return TextField(
          controller: _textCtrls[field.propertyName],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: deco.copyWith(labelText: '$label$requiredMark'),
        );
      case RequestFieldDataType.date:
        final d = _dates[field.propertyName];
        return InkWell(
          onTap: () => _pickDate(field),
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: deco.copyWith(
              labelText: '$label$requiredMark',
              suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
            ),
            child: Text(
              d == null
                  ? AppLocalizations.of(context).selectDate
                  : dateFmt.format(d),
            ),
          ),
        );
      case RequestFieldDataType.file:
        final file = _files[field.propertyName];
        return OutlinedButton.icon(
          onPressed: () => _pickFile(field),
          icon: const Icon(Icons.attach_file_rounded),
          label: Text(
            file?.name ?? '$label$requiredMark',
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            alignment: Alignment.centerLeft,
            foregroundColor: scheme.onSurface,
          ),
        );
      case RequestFieldDataType.unknown:
        return const SizedBox.shrink();
    }
  }
}
