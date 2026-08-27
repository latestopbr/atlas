import 'package:atlas/core/failure.dart';

/// The result of an operation that can fail with a known [Failure] type,
/// without resorting to exceptions for expected outcomes.
sealed class Result<T, F extends Failure> {
  const Result();

  bool get isOk => this is Ok<T, F>;

  bool get isErr => this is Err<T, F>;

  /// The success value, or null if this is an [Err].
  T? get valueOrNull => switch (this) {
        Ok<T, F>(value: final value) => value,
        Err<T, F>() => null,
      };

  /// The failure, or null if this is an [Ok].
  F? get failureOrNull => switch (this) {
        Ok<T, F>() => null,
        Err<T, F>(failure: final failure) => failure,
      };

  R when<R>({
    required R Function(T value) ok,
    required R Function(F failure) err,
  }) =>
      switch (this) {
        Ok<T, F>(value: final value) => ok(value),
        Err<T, F>(failure: final failure) => err(failure),
      };
}

final class Ok<T, F extends Failure> extends Result<T, F> {
  const Ok(this.value);

  final T value;
}

final class Err<T, F extends Failure> extends Result<T, F> {
  const Err(this.failure);

  final F failure;
}
