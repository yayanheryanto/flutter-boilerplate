/// Status verifikasi akun (KYC) dari `GET /profile` (`kyc_status`).
enum KycStatus {
  /// Belum pernah submit verifikasi.
  unverified,

  /// Sudah submit, menunggu review.
  pending,

  /// Lolos verifikasi.
  verified,

  /// Ditolak; boleh verifikasi ulang (alasan di [UserProfile.kycRejectionReason]).
  rejected,
}

/// Status akun dari `GET /profile` (`account_status`).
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

  /// Alasan penolakan bila [kycStatus] = [KycStatus.rejected].
  final String? kycRejectionReason;
  final ProfileInfo? profile;
  final AddressInfo? address;
  final BankInfo? bank;

  const UserProfile({
    required this.userId,
    required this.account,
    required this.kycStatus,
    this.accountStatus = AccountStatus.active,
    this.kycRejectionReason,
    this.profile,
    this.address,
    this.bank,
  });

  bool get isAccountVerified => kycStatus == KycStatus.verified;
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

class AddressInfo {
  final String address;
  final String rt;
  final String rw;
  final String province;
  final String city;
  final String district;
  final String subDistrict;

  const AddressInfo({
    required this.address,
    required this.rt,
    required this.rw,
    required this.province,
    required this.city,
    required this.district,
    required this.subDistrict,
  });
}

class BankInfo {
  /// Kode bank 3 digit (`bank_code`); kosong bila backend tidak mengirim.
  final String bankCode;
  final String bankName;
  final String accountNumber;
  final String accountHolderName;

  const BankInfo({
    this.bankCode = '',
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderName,
  });
}
