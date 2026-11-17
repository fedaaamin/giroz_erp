import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';

/// Throws [ApiException] when the envelope says the call failed.
void requireSuccess(Map<String, dynamic>? body) {
  if (body == null) return;
  final envelope = ApiEnvelope.unwrapNestedResult(body);
  final parsed = ApiResponse.fromJson(envelope, (_) => null);
  if (!parsed.success) {
    throw ApiException(message: parsed.message, errors: parsed.errors);
  }
}

/// Parses `Data` with [parse]. Returns [empty] when body or data is missing.
T requireData<T>(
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
