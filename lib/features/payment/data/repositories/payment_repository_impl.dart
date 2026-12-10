import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/domain/entities/payment_instruction.dart';
import 'package:emas/features/payment/domain/repositories/payment_repository.dart';

@LazySingleton(as: PaymentRepository)
class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource _remote;

  PaymentRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, Payment>> getPayment(String paymentId) =>
      _guard(() async => (await _remote.getPayment(paymentId)).toEntity());

  @override
  Future<Either<AppFailure, List<PaymentInstruction>>> getInstructions(String methodId) =>
      _guard(() async => (await _remote.getInstructions(methodId)).toEntities());

  @override
  Future<Either<AppFailure, Payment>> simulatePaid(String paymentId) =>
      _guard(() async => (await _remote.simulatePaid(paymentId)).toEntity());

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'PaymentRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
