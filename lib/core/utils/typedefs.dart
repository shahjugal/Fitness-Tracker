import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';

typedef ResultFuture<T> = Future<Result<T, Failure>>;
typedef ResultStream<T> = Stream<Result<T, Failure>>;
typedef ResultVoid = Future<Result<void, Failure>>;
