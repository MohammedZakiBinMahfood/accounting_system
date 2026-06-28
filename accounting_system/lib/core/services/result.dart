import 'failure.dart';

abstract class Result<T> {
  const Result();

  factory Result.success(T data) = Success<T>;
  factory Result.failure(Failure failure) = Error<T>;

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Error<T>;

  T? get data => isSuccess ? (this as Success<T>).data : null;
  Failure? get failure => isFailure ? (this as Error<T>).failure : null;
}

class Success<T> extends Result<T> {
  @override
  final T data;
  const Success(this.data);
}

class Error<T> extends Result<T> {
  @override
  final Failure failure;
  const Error(this.failure);
}
