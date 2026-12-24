import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/repositories/profile_repository.dart';

/// Profil untuk halaman Pengaturan Profil, lengkap dengan nama wilayah & bank.
///
/// `GET /auth/me` hanya mengirim id-nya; nama dicari di daftar wilayah & bank
/// milik fitur KYC. Nama yang gagal dimuat dibiarkan kosong — profil tetap
/// tampil.
@injectable
class GetProfileSettingsUseCase extends UseCaseNoParams<UserProfile> {
  final ProfileRepository _profileRepository;
  final KycRepository _kycRepository;

  GetProfileSettingsUseCase(this._profileRepository, this._kycRepository);

  @override
  Future<Either<AppFailure, UserProfile>> call() async {
    final result = await _profileRepository.getProfile();
    return result.fold<Future<Either<AppFailure, UserProfile>>>(
      (failure) async => Left(failure),
      (profile) async => Right(await _withNames(profile)),
    );
  }

  Future<UserProfile> _withNames(UserProfile profile) async {
    final address = profile.address;
    final bank = profile.bank;
    // Dimulai bersamaan, lalu ditunggu.
    final addressFuture = address == null ? null : _nameAddress(address);
    final bankFuture = bank == null ? null : _nameBank(bank);
    return profile.copyWith(address: await addressFuture, bank: await bankFuture);
  }

  Future<AddressInfo> _nameAddress(AddressInfo a) async {
    final names = await Future.wait([
      _regionName(RegionLevel.province, a.provinceId),
      _regionName(RegionLevel.city, a.cityId, parentId: a.provinceId),
      _regionName(RegionLevel.district, a.districtId, parentId: a.cityId),
      _regionName(RegionLevel.village, a.subDistrictId, parentId: a.districtId),
    ]);
    return a.withNames(province: names[0], city: names[1], district: names[2], subDistrict: names[3]);
  }

  Future<String> _regionName(RegionLevel level, String id, {String? parentId}) async {
    if (id.isEmpty || (parentId != null && parentId.isEmpty)) return '';
    final result = await _kycRepository.getRegions(level, parentId: parentId);
    return result.fold<String>((_) => '', (regions) {
      for (final region in regions) {
        if (region.id == id) return region.name;
      }
      return '';
    });
  }

  Future<BankInfo> _nameBank(BankInfo b) async {
    final result = await _kycRepository.getBanks();
    return result.fold<BankInfo>((_) => b, (banks) {
      for (final bank in banks) {
        if (bank.code == b.bankCode) return b.withName(bank.name);
      }
      return b;
    });
  }
}
