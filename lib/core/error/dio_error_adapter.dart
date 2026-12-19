import 'package:dio/dio.dart';
import 'package:fitness_tracker/core/error/failures.dart';

abstract final class DioErrorAdapter {
  static Failure toFailure(DioException exception) => switch (exception.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout ||
        DioExceptionType.connectionError =>
          const NetworkFailure(),
        DioExceptionType.badResponse => switch (exception.response?.statusCode) {
            401 || 403 => const UnauthorizedFailure(),
            404 => NotFoundFailure(
                message: exception.message ?? 'Resource not found',
              ),
            final int status => ServerFailure(
                message: exception.message ?? 'Server error',
                statusCode: status,
              ),
            null => const ServerFailure(message: 'Server error'),
          },
        DioExceptionType.cancel =>
          const ValidationFailure(message: 'Request cancelled'),
        DioExceptionType.badCertificate =>
          const NetworkFailure(message: 'Invalid server certificate'),
        DioExceptionType.unknown => const UnexpectedFailure(),
      };
}
