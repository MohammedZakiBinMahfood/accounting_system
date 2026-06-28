class Failure {
  final String message;
  final String? code;
  final Object? exception;

  const Failure({
    required this.message,
    this.code,
    this.exception,
  });

  @override
  String toString() => 'Failure(message: $message, code: $code, exception: $exception)';
}
