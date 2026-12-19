import 'package:fitness_tracker/core/utils/typedefs.dart';

abstract interface class UseCase<T, Params> {
  ResultFuture<T> call(Params params);
}

abstract interface class NoParamsUseCase<T> {
  ResultFuture<T> call();
}

abstract interface class StreamUseCase<T, Params> {
  ResultStream<T> call(Params params);
}

final class NoParams {
  const NoParams();
}
