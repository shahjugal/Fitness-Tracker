sealed class Result<S, F> {
  const Result();

  const factory Result.success(S value) = Success<S, F>;
  const factory Result.failure(F failure) = Err<S, F>;

  R fold<R>({
    required R Function(S value) onSuccess,
    required R Function(F failure) onFailure,
  }) =>
      switch (this) {
        Success(:final value) => onSuccess(value),
        Err(:final failure) => onFailure(failure),
      };

  bool get isSuccess => this is Success<S, F>;
  bool get isFailure => this is Err<S, F>;

  S? get valueOrNull => switch (this) {
        Success(:final value) => value,
        Err() => null,
      };
}

final class Success<S, F> extends Result<S, F> {
  const Success(this.value);
  final S value;
}

final class Err<S, F> extends Result<S, F> {
  const Err(this.failure);
  final F failure;
}
