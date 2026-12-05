class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.retryAfter,
    this.isCancelled = false,
  });
  final String message;
  final int? statusCode;
  final int? retryAfter;

  /// Verdadero cuando el usuario canceló la operación; no es un fallo.
  final bool isCancelled;
  @override
  String toString() => message;
}
