import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/data/create_request_field_builder.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/create/create_request_sheet_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/create/show_create_request_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CreateRequestSheet extends StatefulWidget {
  const CreateRequestSheet({
    super.key,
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
  State<CreateRequestSheet> createState() => _CreateRequestSheetState();
}

class _CreateRequestSheetState extends State<CreateRequestSheet> {
  late int _typeId;
  final Map<String, TextEditingController> _textCtrls = {};
  final Map<String, DateTime?> _dates = {};
  final Map<String, PlatformFile?> _files = {};

  RequestTypeInfo get _selected => widget.types.firstWhere(
        (t) => t.id == _typeId,
        orElse: () => widget.types.first,
      );

  List<RequestTypeField> get _formFields =>
      CreateRequestFieldBuilder.formFieldsFor(_selected);

  Map<String, String> get _textValues => {
        for (final e in _textCtrls.entries) e.key: e.value.text,
      };

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTypeId;
    _typeId = (initial != null && widget.types.any((t) => t.id == initial))
        ? initial
        : widget.types.first.id;
    _syncControllers();
    _applyInitialValues();
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncControllers() {
    for (final f in _formFields) {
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

  void _applyInitialValues() {
    for (final e in widget.initialValues.entries) {
      final raw = e.value.trim();
      if (raw.isEmpty) continue;
      final ctrl = _textCtrls[e.key];
      if (ctrl != null) {
        ctrl.text = raw;
        continue;
      }
      final date = DateTime.tryParse(raw);
      if (date != null && _dates.containsKey(e.key)) {
        _dates[e.key] = date;
      }
    }
  }

  void _onTypeChanged(int id) {
    setState(() {
      _typeId = id;
      _syncControllers();
    });
  }

  String? _validate() => CreateRequestFieldBuilder.validate(
        formFields: _formFields,
        textValues: _textValues,
        dates: _dates,
        files: _files,
      );

  Future<void> _submit() async {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    final fields = await CreateRequestFieldBuilder.buildFields(
      formFields: _formFields,
      textValues: _textValues,
      dates: _dates,
      files: _files,
    );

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
    final deco = widget.fieldDeco(scheme, isDark);

    return CreateRequestSheetBody(
      title: widget.title ?? l10n.newRequest,
      typeId: _typeId,
      types: widget.types,
      lockType: widget.lockType,
      fieldDecoration: deco,
      formFields: _formFields,
      dateFormat: DateFormat('yyyy-MM-dd'),
      textControllers: _textCtrls,
      dates: _dates,
      files: _files,
      requestTypeLabel: l10n.requestType,
      selectDateLabel: l10n.selectDate,
      submitLabel: l10n.submitRequest,
      onTypeChanged: _onTypeChanged,
      onSubmit: _submit,
      onPickDate: _pickDate,
      onPickFile: _pickFile,
    );
  }
}
