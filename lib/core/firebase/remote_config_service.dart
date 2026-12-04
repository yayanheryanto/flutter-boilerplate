import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/utils/app_logger.dart';

/// Nilai Firebase Remote Config yang dipakai aplikasi, dalam bentuk getter
/// bertipe. Nama key, default, dan validasi hanya ada di implementasi, jadi
/// pemakai tidak perlu tahu key mentahnya.
///
/// Firebase nonaktif / belum di-fetch → nilai default.
abstract class RemoteConfigService {
  /// Pasang default & ambil nilai terbaru di belakang (tidak menahan start).
  Future<void> initialize();

  /// Ambil & aktifkan nilai terbaru dari server.
  Future<void> fetchAndActivate();

  /// Base URL API (`base_url`), selalu URL http(s) yang valid. Kosong / tidak
  /// valid → [AppConfig.defaultBaseUrl]. Dibaca sekali saat start (lihat
  /// `setupRemoteConfig`), bukan per request.
  String get baseUrl;

  /// Wajib "Cek Rekening" di halaman Informasi Data Bank, sama untuk semua
  /// bank (`is_required_check_account_no`, default `false`):
  /// - `true` → tombol Cek Rekening tampil, Atas Nama terisi dari hasil cek;
  /// - `false` → tanpa Cek Rekening, Atas Nama diisi manual.
  bool get isRequiredCheckAccountNo;
}

@LazySingleton(as: RemoteConfigService)
class FirebaseRemoteConfigService implements RemoteConfigService {
  static const _baseUrlKey = 'base_url';
  static const _isRequiredCheckAccountNoKey = 'is_required_check_account_no';

  FirebaseRemoteConfig? _remoteConfig;

  Map<String, dynamic> get _defaults => {
        _baseUrlKey: AppConfig.defaultBaseUrl,
        _isRequiredCheckAccountNoKey: false,
      };

  @override
  Future<void> initialize() async {
    if (!AppConfig.isFirebaseEnabled) return;

    try {
      final config = FirebaseRemoteConfig.instance;
      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: AppConfig.isDev ? Duration.zero : const Duration(hours: 1),
        ),
      );
      await config.setDefaults(_defaults);
      _remoteConfig = config;
    } catch (e) {
      AppLogger.w('Remote Config gagal disiapkan, pakai default: $e');
      return;
    }
    // Tidak ditunggu agar start aplikasi tidak tertahan (mis. offline): sampai
    // fetch selesai dipakai nilai aktif terakhir, atau default.
    unawaited(fetchAndActivate());
  }

  @override
  Future<void> fetchAndActivate() async {
    try {
      await _remoteConfig?.fetchAndActivate();
    } catch (e) {
      AppLogger.w('Remote Config fetch gagal: $e');
    }
  }

  @override
  String get baseUrl {
    final value = (_remoteConfig?.getString(_baseUrlKey) ?? '').trim();
    final uri = Uri.tryParse(value);
    final valid = uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
    return valid ? value : AppConfig.defaultBaseUrl;
  }

  @override
  bool get isRequiredCheckAccountNo =>
      _remoteConfig?.getBool(_isRequiredCheckAccountNoKey) ?? _defaults[_isRequiredCheckAccountNoKey] as bool;
}
