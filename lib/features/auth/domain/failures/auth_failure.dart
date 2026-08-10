enum AuthFailureCode {
  emptyFields,
  unknown,
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.code, [this.message]);

  final AuthFailureCode code;
  final String? message;

  @override
  String toString() => message ?? code.name;
}
