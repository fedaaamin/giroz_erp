import 'package:giroz_erp/core/networking/json_fields.dart';

/// Giroz envelope: `{ Success, Message, Data }` — sometimes `Result` instead of `Data`.
class ApiEnvelope {
  const ApiEnvelope._();

  /// `{ Result: { Success, Data } }` with no outer Success → read inner map.
  static Map<String, dynamic> unwrapNestedResult(Map<String, dynamic> body) {
    final result = jsonAt(body, 'Result');
    if (result is Map && jsonAt(body, 'Success') == null) {
      return Map<String, dynamic>.from(result);
    }
    return body;
  }

  /// `{ Result: { ...payload } }` with no outer Data → read inner map.
  static Map<String, dynamic> unwrapResultWhenDataMissing(
    Map<String, dynamic> body,
  ) {
    final result = jsonAt(body, 'Result');
    final hasData = body.containsKey('Data') || body.containsKey('data');
    if (result is Map && !hasData) {
      return Map<String, dynamic>.from(result);
    }
    return body;
  }

  static bool isSuccess(Map<String, dynamic> json) {
    if (json.containsKey('Success') || json.containsKey('success')) {
      return jsonFlag(jsonAt(json, 'Success'));
    }
    if (json.containsKey('Succeeded') || json.containsKey('succeeded')) {
      return jsonFlag(json['Succeeded'] ?? json['succeeded']);
    }
    return true;
  }

  static String messageOf(Map<String, dynamic> json, [String fallback = '']) {
    final text = jsonText(jsonAt(json, 'Message'));
    return text.isEmpty ? fallback : text;
  }

  static Object? payload(Map<String, dynamic> envelope) {
    return jsonAt(envelope, 'Data') ?? jsonAt(envelope, 'Result') ?? envelope;
  }
}
