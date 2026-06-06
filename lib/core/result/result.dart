import '../errors/app_exception.dart';

sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppException error) failure,
  }) {
    final value = this;
    if (value is Success<T>) return success(value.data);
    return failure((value as Failure<T>).error);
  }
}

class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

class Failure<T> extends Result<T> {
  const Failure(this.error);

  final AppException error;
}

Future<Result<T>> guardResult<T>(Future<T> Function() action) async {
  try {
    return Success<T>(await action());
  } on AppException catch (error) {
    return Failure<T>(error);
  } catch (error) {
    return Failure<T>(ApiException('حدث خطأ غير متوقع', details: error));
  }
}
