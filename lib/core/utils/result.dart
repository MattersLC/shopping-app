import '../error/failures.dart';

sealed class Result<T> {
  const Result();
  TResult fold<TResult>(
    TResult Function(Failure failure) onFailure,
    TResult Function(T data) onSuccess,
  );
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  TResult fold<TResult>(
    TResult Function(Failure failure) onFailure,
    TResult Function(T data) onSuccess,
  ) {
    return onSuccess(data);
  }
}

class FailureResult<T> extends Result<T> {
  final Failure failure;
  const FailureResult(this.failure);

  @override
  TResult fold<TResult>(
    TResult Function(Failure failure) onFailure,
    TResult Function(T data) onSuccess,
  ) {
    return onFailure(failure);
  }
}
