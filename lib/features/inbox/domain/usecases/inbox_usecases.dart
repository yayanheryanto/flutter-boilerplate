import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/entities/push_device.dart';
import 'package:emas/features/inbox/domain/repositories/inbox_repository.dart';

/// Notifikasi per halaman; params = `(page, perPage)`.
@injectable
class GetNotificationsUseCase extends UseCase<InboxPage, ({int page, int perPage})> {
  final InboxRepository _repository;

  GetNotificationsUseCase(this._repository);

  @override
  Future<Either<AppFailure, InboxPage>> call(({int page, int perPage}) params) =>
      _repository.getNotifications(page: params.page, perPage: params.perPage);
}

@injectable
class GetNotificationDetailUseCase extends UseCase<InboxNotification, String> {
  final InboxRepository _repository;

  GetNotificationDetailUseCase(this._repository);

  /// [params] = id notifikasi.
  @override
  Future<Either<AppFailure, InboxNotification>> call(String params) => _repository.getNotificationDetail(params);
}

/// Jumlah notifikasi belum dibaca untuk badge lonceng.
@injectable
class GetUnreadNotificationCountUseCase extends UseCaseNoParams<int> {
  final InboxRepository _repository;

  GetUnreadNotificationCountUseCase(this._repository);

  @override
  Future<Either<AppFailure, int>> call() => _repository.getUnreadCount();
}

@injectable
class MarkNotificationReadUseCase extends UseCase<Unit, String> {
  final InboxRepository _repository;

  MarkNotificationReadUseCase(this._repository);

  /// [params] = id notifikasi.
  @override
  Future<Either<AppFailure, Unit>> call(String params) => _repository.markRead(params);
}

@injectable
class MarkAllNotificationsReadUseCase extends UseCaseNoParams<Unit> {
  final InboxRepository _repository;

  MarkAllNotificationsReadUseCase(this._repository);

  @override
  Future<Either<AppFailure, Unit>> call() => _repository.markAllRead();
}

/// Kirim token push perangkat ke backend (setelah login & saat token baru).
@injectable
class RegisterPushDeviceUseCase extends UseCase<Unit, PushDevice> {
  final InboxRepository _repository;

  RegisterPushDeviceUseCase(this._repository);

  @override
  Future<Either<AppFailure, Unit>> call(PushDevice params) => _repository.registerDevice(params);
}
