import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_sheet_body.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/create/create_request_sheet_form_ops.dart';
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

  RequestTypeInfo get _selected => widget.types.firstWhere(
        (t) => t.id == _typeId,
        orElse: () => widget.types.first,
      );

  List<RequestTypeField> get _formFields =>
      CreateRequestSheetFormOps.formFieldsFor(_selected);

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTypeId;
    _typeId = (initial != null && widget.types.any((t) => t.id == initial))
        ? initial
        : widget.types.first.id;
    _syncControllers();
    CreateRequestSheetFormOps.applyInitialValues(
      values: widget.initialValues,
      textCtrls: _textCtrls,
      dates: _dates,
    );
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncControllers() {
    CreateRequestSheetFormOps.ensureControllers(
      fields: _formFields,
      textCtrls: _textCtrls,
      dates: _dates,
      files: _files,
    );
  }

  void _onTypeChanged(int id) {
    setState(() {
      _typeId = id;
      _syncControllers();
    });
  }

  String? _validate() => CreateRequestSheetFormOps.validate(
        formFields: _formFields,
        textCtrls: _textCtrls,
        dates: _dates,
        files: _files,
      );

  Future<void> _submit() async {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    final fields = await CreateRequestSheetFormOps.buildFields(
      formFields: _formFields,
      textCtrls: _textCtrls,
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
