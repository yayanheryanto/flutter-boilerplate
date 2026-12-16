import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';

abstract class UseCase<T, Params> {
  Future<Either<AppFailure, T>> call(Params params);
}

abstract class UseCaseNoParams<T> {
  Future<Either<AppFailure, T>> call();
}

abstract class StreamUseCase<T, Params> {
  Stream<Either<AppFailure, T>> call(Params params);
}

class NoParams {
  const NoParams();
}
