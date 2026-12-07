import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/inbox/data/datasources/inbox_remote_datasource.dart';
import 'package:emas/features/inbox/data/models/push_device_request_model.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/entities/push_device.dart';
import 'package:emas/features/inbox/domain/repositories/inbox_repository.dart';

@LazySingleton(as: InboxRepository)
class InboxRepositoryImpl implements InboxRepository {
  final InboxRemoteDataSource _remote;

  InboxRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, List<InboxNotification>>> getNotifications() {
    return _guard(() async {
      final model = await _remote.getNotifications();
      return model.items.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<AppFailure, InboxNotification>> getNotificationDetail(String id) {
    return _guard(() async => (await _remote.getNotificationDetail(id)).toEntity());
  }

  @override
  Future<Either<AppFailure, int>> getUnreadCount() {
    // Memakai `unread_count` dari daftar; ganti ke endpoint khusus bila
    // backend menyediakannya.
    return _guard(() async => (await _remote.getNotifications()).unreadCount);
  }

  @override
  Future<Either<AppFailure, Unit>> markRead(String id) {
    return _guard(() async {
      await _remote.markRead(id);
      return unit;
    });
  }

  @override
  Future<Either<AppFailure, Unit>> markAllRead() {
    return _guard(() async {
      await _remote.markAllRead();
      return unit;
    });
  }

  @override
  Future<Either<AppFailure, Unit>> registerDevice(PushDevice device) {
    return _guard(() async {
      await _remote.registerDevice(PushDeviceRequestModel(device));
      return unit;
    });
  }

  @override
  Future<Either<AppFailure, Unit>> unregisterDevice(String deviceId) {
    return _guard(() async {
      await _remote.unregisterDevice(deviceId);
      return unit;
    });
  }

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      // Detail teknis hanya ke log; user melihat pesan umum.
      AppLogger.e('Unexpected error', tag: 'InboxRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
