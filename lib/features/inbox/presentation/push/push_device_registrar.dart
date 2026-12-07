import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';

import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/core/services/device_id_service.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/auth/domain/usecases/auth/get_cached_usecase.dart';
import 'package:emas/features/inbox/domain/entities/push_device.dart';
import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

/// Menyambungkan token FCM perangkat ini ke akun yang login.
///
/// - [register] dipanggil saat masuk dashboard (setelah login / buka aplikasi
///   dengan sesi tersimpan): kirim `POST /devices`.
/// - Token diperbarui Firebase → kirim ulang, hanya bila masih login.
/// - Logout: server menghapus token perangkat ini di `POST /auth/logout`
///   (body berisi `device_id`).
///
/// Gagal mendaftar tidak mengganggu user (dicoba lagi saat dashboard dibuka
/// berikutnya). Firebase nonaktif → tidak ada token, tidak ada request.
@lazySingleton
class PushDeviceRegistrar {
  final NotificationService _notifications;
  final DeviceIdService _deviceId;
  final RegisterPushDeviceUseCase _register;
  final GetCachedAuthUseCase _getCachedAuth;

  StreamSubscription<String>? _tokenSub;

  PushDeviceRegistrar(this._notifications, this._deviceId, this._register, this._getCachedAuth);

  /// Dikirim setiap dashboard dibuat (sekali per sesi / buka aplikasi), tanpa
  /// cek "sudah pernah": logout menghapus token di server, jadi login
  /// berikutnya (user sama atau lain, token sama) harus mendaftar ulang.
  /// `POST /devices` bersifat upsert, aman dikirim berulang.
  Future<void> register() async {
    _tokenSub ??= _notifications.onTokenRefresh.listen((token) => unawaited(_send(token)));
    final token = await _notifications.getToken();
    if (token != null) await _send(token);
  }

  /// Dipanggil get_it saat singleton dilepas.
  @disposeMethod
  Future<void> dispose() async {
    await _tokenSub?.cancel();
    _tokenSub = null;
  }

  /// Kirim token hanya bila user login (token baru bisa datang saat logout).
  Future<void> _send(String token) async {
    final auth = await _getCachedAuth();
    final loggedIn = auth.fold((_) => false, (a) => a != null);
    if (!loggedIn) return;

    final device = PushDevice(
      deviceId: await _deviceId.getDeviceId(),
      fcmToken: token,
      platform: Platform.isIOS ? 'ios' : 'android',
    );
    final result = await _register(device);
    result.fold(
      (failure) => AppLogger.w('Gagal mendaftarkan token push: ${failure.message}', tag: 'Push'),
      (_) {},
    );
  }
}
