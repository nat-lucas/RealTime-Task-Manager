/// A lightweight success/failure wrapper used by repositories so callers can
/// react to failures without relying on thrown exceptions crossing layers.
sealed class Result<T> {
  const Result();

  /// Creates a successful result carrying [value].
  const factory Result.ok(T value) = Ok<T>;

  /// Creates a failed result carrying an [error] and optional [stackTrace].
  const factory Result.err(Object error, [StackTrace? stackTrace]) = Err<T>;

  /// Whether this result represents success.
  bool get isOk => this is Ok<T>;

  /// Whether this result represents failure.
  bool get isErr => this is Err<T>;

  /// Returns the value when successful, otherwise `null`.
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };
}

/// Successful [Result] carrying a [value].
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  /// The success payload.
  final T value;
}

/// Failed [Result] carrying an [error] and optional [stackTrace].
final class Err<T> extends Result<T> {
  const Err(this.error, [this.stackTrace]);

  /// The captured error object.
  final Object error;

  /// The stack trace at the point of failure, if any.
  final StackTrace? stackTrace;
}
