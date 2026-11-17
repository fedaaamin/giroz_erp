import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';

/// Shared HR API response parsing for junior-readable repos.
T hrRequireData<T>(
  Map<String, dynamic>? body,
  T Function(Map<String, dynamic> json) parse, {
  required T empty,
}) {
  if (body == null) return empty;

  final envelope = ApiEnvelope.unwrapNestedResult(body);
  final parsed = ApiResponse.fromJson(envelope, (raw) {
    if (raw == null) return null;
    if (raw is! Map) return null;
    return parse(Map<String, dynamic>.from(raw));
  });
  if (!parsed.success) {
    throw ApiException(message: parsed.message, errors: parsed.errors);
  }
  return parsed.data ?? empty;
}

String hrFormatDateYmd(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
