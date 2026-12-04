import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';

abstract class ProfileRepository {
  /// Profil user yang sedang login dari server; hasilnya disimpan ke cache.
  Future<Either<AppFailure, UserProfile>> getProfile();

  /// Profil terakhir yang tersimpan untuk [userId]; `null` bila tidak ada
  /// (atau milik user lain — mis. setelah ganti akun).
  Future<Either<AppFailure, UserProfile?>> getCachedProfile({required String userId});

  /// Perbarui status verifikasi di cache (mis. `verified` setelah submit KYC)
  /// agar dashboard langsung menampilkan status terbaru.
  Future<Either<AppFailure, Unit>> cacheKycStatus(KycStatus status);
}
