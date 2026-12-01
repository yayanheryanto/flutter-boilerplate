/// Data halaman Pengaturan Profil (`GET /profile`).
///
/// [profile], [address], dan [bank] `null` bila akun belum verifikasi (KYC).
class UserProfile {
  final AccountInfo account;
  final bool isAccountVerified;
  final ProfileInfo? profile;
  final AddressInfo? address;
  final BankInfo? bank;

  const UserProfile({
    required this.account,
    required this.isAccountVerified,
    this.profile,
    this.address,
    this.bank,
  });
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
  final String bankName;
  final String accountNumber;
  final String accountHolderName;

  const BankInfo({
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderName,
  });
}
