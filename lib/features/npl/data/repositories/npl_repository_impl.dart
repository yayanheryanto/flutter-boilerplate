import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/npl/data/datasources/npl_remote_datasource.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';
import 'package:emas/features/npl/domain/repositories/npl_repository.dart';

@LazySingleton(as: NplRepository)
class NplRepositoryImpl implements NplRepository {
  final NplRemoteDataSource _remote;

  NplRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, NplProduct>> getProduct(String productId) =>
      _guard(() async => (await _remote.getProduct(productId)).toEntity());

  @override
  Future<Either<AppFailure, List<PaymentMethod>>> getPaymentMethods() =>
      _guard(() async => (await _remote.getPaymentMethods()).toEntities());

  @override
  Future<Either<AppFailure, NplOrder>> createOrder({
    required List<NplCartItem> items,
    required String paymentMethodId,
  }) =>
      _guard(() async {
        final body = {
          'items': [
            for (final item in items)
              {
                'product_id': item.productId,
                'branch_code': item.branchCode,
                'schedule_id': item.scheduleId,
                'quantity': item.quantity,
              },
          ],
          'payment_method_id': paymentMethodId,
        };
        return (await _remote.createOrder(body)).toEntity();
      });

  @override
  Future<Either<AppFailure, NplPage<NplOrder>>> getOrders({
    required String status,
    required int page,
    required int perPage,
  }) =>
      _guard(() async => (await _remote.getOrders(status, page, perPage)).toEntity());

  @override
  Future<Either<AppFailure, NplPage<PurchasedNpl>>> getNpls({
    required String status,
    required int page,
    required int perPage,
  }) =>
      _guard(() async => (await _remote.getNpls(status, page, perPage)).toEntity());

  @override
  Future<Either<AppFailure, NplOrder>> getOrder(String orderId) =>
      _guard(() async => (await _remote.getOrder(orderId)).toEntity());

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'NplRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
