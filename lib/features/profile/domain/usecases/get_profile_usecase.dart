import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/repositories/profile_repository.dart';

/// Data akun & status verifikasi (dashboard). Halaman Pengaturan Profil memakai
/// `GetProfileSettingsUseCase` yang juga melengkapi nama wilayah & bank.
@injectable
class GetProfileUseCase extends UseCaseNoParams<UserProfile> {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  @override
  Future<Either<AppFailure, UserProfile>> call() => _repository.getProfile();
}

/// Profil tersimpan (cache) milik user yang login — untuk
/// tampilan seketika sebelum [GetProfileUseCase] selesai.
@injectable
class GetCachedProfileUseCase extends UseCase<UserProfile?, String> {
  final ProfileRepository _repository;

  GetCachedProfileUseCase(this._repository);

  /// [params] = user id yang sedang login.
  @override
  Future<Either<AppFailure, UserProfile?>> call(String params) => _repository.getCachedProfile(userId: params);
}

/// Simpan status verifikasi ke cache profil (mis. `verified` setelah submit KYC).
@injectable
class CacheKycStatusUseCase extends UseCase<Unit, KycStatus> {
  final ProfileRepository _repository;

  CacheKycStatusUseCase(this._repository);

  @override
  Future<Either<AppFailure, Unit>> call(KycStatus params) => _repository.cacheKycStatus(params);
}
