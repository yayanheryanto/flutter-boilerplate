import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/entities/push_device.dart';

abstract class InboxRepository {
  /// Semua notifikasi user, urut terbaru dulu.
  Future<Either<AppFailure, List<InboxNotification>>> getNotifications();

  /// Satu notifikasi lengkap (halaman detail / dibuka dari push).
  Future<Either<AppFailure, InboxNotification>> getNotificationDetail(String id);

  /// Jumlah notifikasi belum dibaca (untuk badge lonceng).
  Future<Either<AppFailure, int>> getUnreadCount();

  Future<Either<AppFailure, Unit>> markRead(String id);

  Future<Either<AppFailure, Unit>> markAllRead();

  /// Daftarkan / perbarui token push perangkat ini untuk user yang login.
  Future<Either<AppFailure, Unit>> registerDevice(PushDevice device);

  /// Hapus token push perangkat ini (sebelum logout).
  Future<Either<AppFailure, Unit>> unregisterDevice(String deviceId);
}
