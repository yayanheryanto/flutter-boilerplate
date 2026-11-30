import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';

/// Base use case with parameters
abstract class UseCase<T, Params> {
  Future<Either<AppFailure, T>> call(Params params);
}

/// Base use case without parameters
abstract class UseCaseNoParams<T> {
  Future<Either<AppFailure, T>> call();
}

/// Base stream use case with parameters
abstract class StreamUseCase<T, Params> {
  Stream<Either<AppFailure, T>> call(Params params);
}

/// No params placeholder
class NoParams {
  const NoParams();
}
