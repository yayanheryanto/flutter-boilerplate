import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:emas/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/repositories/profile_repository.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remote;
  final ProfileLocalDataSource _local;

  ProfileRepositoryImpl(this._remote, this._local);

  @override
  Future<Either<AppFailure, UserProfile>> getProfile() {
    return _guard(() async {
      final model = await _remote.getProfile();
      try {
        await _local.save(model);
      } on CacheException catch (e) {
        // Cache gagal tidak boleh menggagalkan data dari server.
        AppLogger.w('Gagal menyimpan cache profil: ${e.message}', tag: 'ProfileRepository');
      }
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, UserProfile?>> getCachedProfile({required String userId}) {
    return _guard(() async {
      final model = await _local.get();
      if (model == null || model.userId != userId) return null;
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, Unit>> cacheKycStatus(KycStatus status) {
    return _guard(() async {
      final model = await _local.get();
      if (model != null) await _local.save(model.withKycStatus(status.name));
      return unit;
    });
  }

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'ProfileRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
