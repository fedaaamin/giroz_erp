/// Generic envelope matching Giroz HR API:
/// `{ Success, Message, Data, Errors }`.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors = const [],
  });

  final bool success;
  final String message;
  final T? data;
  final List<String> errors;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? raw)? parseData,
  ) {
    final rawErrors = json['Errors'] ?? json['errors'];
    final errors = <String>[];
    if (rawErrors is List) {
      for (final e in rawErrors) {
        if (e == null) continue;
        if (e is Map) {
          final msg =
              (e['Message'] ??
                      e['message'] ??
                      e['ErrorMessage'] ??
                      e['errorMessage'] ??
                      e['Description'] ??
                      e['description'])
                  ?.toString();
          if (msg != null && msg.trim().isNotEmpty) {
            errors.add(msg.trim());
            continue;
          }
        }
        errors.add(e.toString());
      }
    }

    final rawData = json['Data'] ?? json['data'];
    final hasSuccessKey =
        json.containsKey('Success') || json.containsKey('success');
    final successRaw = json['Success'] ?? json['success'];
    final success =
        successRaw == true ||
        successRaw == 1 ||
        successRaw?.toString().toLowerCase() == 'true' ||
        (!hasSuccessKey && rawData != null);

    return ApiResponse<T>(
      success: success,
      message: (json['Message'] ?? json['message'] ?? '').toString(),
      data: rawData == null || parseData == null ? null : parseData(rawData),
      errors: errors,
    );
  }
}
