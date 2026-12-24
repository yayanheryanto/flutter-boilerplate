/// Status verifikasi akun (KYC) dari `GET /auth/me` (`status`).
enum KycStatus {
  /// Belum pernah submit verifikasi.
  unverified,

  /// Lolos verifikasi (langsung setelah submit KYC berhasil).
  verified,
}

/// Status akun dari `GET /auth/me` (`status`).
enum AccountStatus {
  active,

  /// Dibekukan — fitur lelang tidak bisa dipakai.
  suspended,
}

/// Data akun user yang login (`GET /profile`): halaman Pengaturan Profil &
/// status verifikasi di dashboard.
///
/// [profile], [address], dan [bank] `null` bila data verifikasi belum ada.
class UserProfile {
  final String userId;
  final AccountInfo account;
  final KycStatus kycStatus;
  final AccountStatus accountStatus;

  final ProfileInfo? profile;
  final AddressInfo? address;
  final BankInfo? bank;

  const UserProfile({
    required this.userId,
    required this.account,
    required this.kycStatus,
    this.accountStatus = AccountStatus.active,
    this.profile,
    this.address,
    this.bank,
  });

  bool get isAccountVerified => kycStatus == KycStatus.verified;

  UserProfile copyWith({AddressInfo? address, BankInfo? bank}) => UserProfile(
        userId: userId,
        account: account,
        kycStatus: kycStatus,
        accountStatus: accountStatus,
        profile: profile,
        address: address ?? this.address,
        bank: bank ?? this.bank,
      );
}

class AccountInfo {
  final String name;
  final String email;
  final String phoneNumber;

  const AccountInfo({
    required this.name,
    required this.email,
    required this.phoneNumber,
  });
}

class ProfileInfo {
  final String registeredAs;

  /// URL foto KTP; `null` = tampilkan placeholder.
  final String? ktpPhotoUrl;
  final String nik;
  final String fullName;
  final String gender;
  final String birthPlace;
  final String birthDate;
  final String occupation;
  final String nationality;

  const ProfileInfo({
    required this.registeredAs,
    this.ktpPhotoUrl,
    required this.nik,
    required this.fullName,
    required this.gender,
    required this.birthPlace,
    required this.birthDate,
    required this.occupation,
    required this.nationality,
  });
}

/// Backend hanya mengirim id wilayah; nama diisi `GetProfileSettingsUseCase`
/// (kosong bila belum/tidak ditemukan).
class AddressInfo {
  final String address;
  final String rt;
  final String rw;
  final String provinceId;
  final String cityId;
  final String districtId;
  final String subDistrictId;
  final String province;
  final String city;
  final String district;
  final String subDistrict;

  const AddressInfo({
    required this.address,
    required this.rt,
    required this.rw,
    this.provinceId = '',
    this.cityId = '',
    this.districtId = '',
    this.subDistrictId = '',
    this.province = '',
    this.city = '',
    this.district = '',
    this.subDistrict = '',
  });

  AddressInfo withNames({
    required String province,
    required String city,
    required String district,
    required String subDistrict,
  }) =>
      AddressInfo(
        address: address,
        rt: rt,
        rw: rw,
        provinceId: provinceId,
        cityId: cityId,
        districtId: districtId,
        subDistrictId: subDistrictId,
        province: province,
        city: city,
        district: district,
        subDistrict: subDistrict,
      );
}

class BankInfo {
  /// Id bank (`bank_id`), sama dengan `Bank.code` di daftar bank.
  final String bankCode;

  /// Diisi `GetProfileSettingsUseCase` dari daftar bank.
  final String bankName;
  final String accountNumber;
  final String accountHolderName;

  const BankInfo({
    this.bankCode = '',
    this.bankName = '',
    required this.accountNumber,
    required this.accountHolderName,
  });

  BankInfo withName(String bankName) => BankInfo(
        bankCode: bankCode,
        bankName: bankName,
        accountNumber: accountNumber,
        accountHolderName: accountHolderName,
      );
}
