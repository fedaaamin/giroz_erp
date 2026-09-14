class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors = const [],
  });

  final String message;
  final int? statusCode;
  final List<String> errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}
