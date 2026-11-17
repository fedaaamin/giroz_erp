import 'package:dio/dio.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';

/// Builds multipart [FormData] for create / update request calls.
class RequestFormDataBuilder {
  const RequestFormDataBuilder._();

  /// UI field name -> API form key.
  static const _formKeyAliases = <String, String>{
    'AttachmentUpload': 'Attachment',
    'LoanMonths': 'LoanRepaymentMonths',
  };

  static FormData build({
    required Map<String, dynamic> fields,
    int? includeType,
  }) {
    final form = FormData();
    if (includeType != null) {
      form.fields.add(MapEntry('RequestType', '$includeType'));
    }

    var hasDetails = false;
    String? vacationStart;
    fields.forEach((key, value) {
      final formKey = _formKeyAliases[key] ?? key;
      if (value is MultipartFile) {
        form.files.add(MapEntry(formKey, value));
        return;
      }
      if (value == null) return;
      final text = value.toString().trim();
      if (text.isEmpty) return;
      if (formKey == 'RequestDetails') hasDetails = true;
      if (formKey == 'VacationStartDate') vacationStart = text;
      form.fields.add(MapEntry(formKey, text));
    });

    if (!hasDetails) {
      throw const ApiException(
        message: 'Request Details required',
        statusCode: 400,
      );
    }
    _addDateFromIfMissing(form, vacationStart);
    return form;
  }

  /// Backend expects DateFrom; vacation sends VacationStartDate.
  static void _addDateFromIfMissing(FormData form, String? vacationStart) {
    if (vacationStart == null) return;
    if (form.fields.any((entry) => entry.key == 'DateFrom')) return;
    form.fields.add(MapEntry('DateFrom', vacationStart));
  }
}
