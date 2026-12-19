sealed class AppException implements Exception {
  const AppException({required this.message, this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppException: $message';
}

final class CacheException extends AppException {
  const CacheException({required super.message, super.cause});
}

final class NetworkException extends AppException {
  const NetworkException({required super.message, super.cause});
}

final class ServerException extends AppException {
  const ServerException({
    required super.message,
    this.statusCode,
    super.cause,
  });

  final int? statusCode;
}

final class NotFoundException extends AppException {
  const NotFoundException({required super.message, super.cause});
}
