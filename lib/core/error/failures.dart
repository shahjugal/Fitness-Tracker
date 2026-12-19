sealed class Failure {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection', super.code});
}

final class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
    this.statusCode,
  });

  final int? statusCode;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Session expired',
    super.code,
  });
}

final class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Local storage error',
    super.code,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message, super.code});
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred',
    super.code,
  });
}
