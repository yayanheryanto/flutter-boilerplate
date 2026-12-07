import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/firebase/firebase_services.dart';
import 'package:emas/core/services/device_id_service.dart';
import 'package:emas/features/auth/domain/usecases/auth/logout_usecase.dart';
import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

enum LogoutStatus { idle, inProgress, success }

/// Keluar dari akun.
///
/// Cubit (bukan Bloc) karena hanya satu aksi tanpa event lain. Memakai
/// `LogoutUseCase` dari domain auth — fitur profil tidak bergantung pada
/// presentation layer fitur auth.
@injectable
class LogoutCubit extends Cubit<LogoutStatus> {
  final LogoutUseCase _logout;
  final UnregisterPushDeviceUseCase _unregisterPushDevice;
  final DeviceIdService _deviceId;
  final AnalyticsService _analytics;
  final CrashlyticsService _crashlytics;

  LogoutCubit(this._logout, this._unregisterPushDevice, this._deviceId, this._analytics, this._crashlytics)
      : super(LogoutStatus.idle);

  Future<void> logout() async {
    if (state == LogoutStatus.inProgress) return;
    emit(LogoutStatus.inProgress);

    // Hapus token push dulu (masih punya sesi). Gagal / lambat tidak menahan
    // logout; backend juga sebaiknya membuang token yang ditolak FCM.
    try {
      await _unregisterPushDevice(await _deviceId.getDeviceId()).timeout(const Duration(seconds: 5));
    } on TimeoutException {
      unawaited(_crashlytics.log('Unregister push device timeout'));
    }

    final result = await _logout();

    // Sesi lokal selalu dihapus oleh repository, jadi kegagalan request ke
    // server (mis. offline) tidak boleh menahan user tetap "login".
    result.fold(
      (failure) => unawaited(_crashlytics.log('Logout remote failed: ${failure.message}')),
      (_) {},
    );
    unawaited(_analytics.setUserId(null));

    if (!isClosed) emit(LogoutStatus.success);
  }
}
