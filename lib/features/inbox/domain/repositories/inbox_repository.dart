import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';

abstract class InboxRepository {
  /// Semua notifikasi user, urut terbaru dulu.
  Future<Either<AppFailure, List<InboxNotification>>> getNotifications();

  /// Jumlah notifikasi belum dibaca (untuk badge lonceng).
  Future<Either<AppFailure, int>> getUnreadCount();

  Future<Either<AppFailure, Unit>> markRead(String id);

  Future<Either<AppFailure, Unit>> markAllRead();
}
