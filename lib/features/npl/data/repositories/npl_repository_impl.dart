import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/npl/data/datasources/npl_remote_datasource.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/domain/repositories/npl_repository.dart';

@LazySingleton(as: NplRepository)
class NplRepositoryImpl implements NplRepository {
  final NplRemoteDataSource _remote;

  NplRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, List<NplProduct>>> getProducts() => _guard(
        () async => (await _remote.getProducts()).items.map((m) => m.toEntity()).toList(growable: false),
      );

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
