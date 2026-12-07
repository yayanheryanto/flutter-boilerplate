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
/// - Logout menghapus token lewat `UnregisterPushDeviceUseCase` (lihat
///   `LogoutCubit`).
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

  /// Token terakhir yang berhasil dikirim, agar tidak mengirim ulang token
  /// yang sama setiap dashboard dibuka.
  String? _sentToken;

  PushDeviceRegistrar(this._notifications, this._deviceId, this._register, this._getCachedAuth);

  Future<void> register() async {
    _tokenSub ??= _notifications.onTokenRefresh.listen((token) => unawaited(_onTokenRefresh(token)));
    final token = await _notifications.getToken();
    if (token == null || token == _sentToken) return;
    await _send(token);
  }

  /// Dipanggil setelah token dihapus di server (logout), agar login
  /// berikutnya mendaftarkan ulang.
  void reset() => _sentToken = null;

  Future<void> _onTokenRefresh(String token) async {
    final auth = await _getCachedAuth();
    final loggedIn = auth.fold((_) => false, (a) => a != null);
    if (loggedIn) await _send(token);
  }

  Future<void> _send(String token) async {
    final device = PushDevice(
      deviceId: await _deviceId.getDeviceId(),
      fcmToken: token,
      platform: Platform.isIOS ? 'ios' : 'android',
    );
    final result = await _register(device);
    result.fold(
      (failure) => AppLogger.w('Gagal mendaftarkan token push: ${failure.message}', tag: 'Push'),
      (_) => _sentToken = token,
    );
  }
}
