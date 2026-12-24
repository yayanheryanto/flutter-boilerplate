import 'package:emas/features/profile/domain/entities/profile_settings.dart';

/// [UserProfile] ⇄ map JSON untuk `extra` GoRouter.
///
/// GoRouter meng-encode `extra` (riwayat navigasi/restorasi), jadi objek yang
/// dikirim lewat `context.push(..., extra: profile)` harus bisa diubah ke JSON.
/// Dipakai saat membuka form KYC mode ubah dari Pengaturan Profil.
abstract final class UserProfileExtra {
  static const String type = 'UserProfile';

  static Map<String, dynamic> encode(UserProfile p) => {
        '__type': type,
        'user_id': p.userId,
        'kyc_status': p.kycStatus.name,
        'account_status': p.accountStatus.name,
        'account': {
          'name': p.account.name,
          'email': p.account.email,
          'phone': p.account.phoneNumber,
        },
        'profile': switch (p.profile) {
          null => null,
          final i => {
              'ktp_photo_url': i.ktpPhotoUrl,
              'nik': i.nik,
              'full_name': i.fullName,
              'gender': i.gender,
              'birth_place': i.birthPlace,
              'birth_date': i.birthDate,
              'occupation': i.occupation,
              'nationality': i.nationality,
            },
        },
        'address': switch (p.address) {
          null => null,
          final a => {
              'address': a.address,
              'rt': a.rt,
              'rw': a.rw,
              'province_id': a.provinceId,
              'city_id': a.cityId,
              'district_id': a.districtId,
              'sub_district_id': a.subDistrictId,
              'province': a.province,
              'city': a.city,
              'district': a.district,
              'sub_district': a.subDistrict,
            },
        },
        'bank': switch (p.bank) {
          null => null,
          final b => {
              'bank_id': b.bankId,
              'bank_name': b.bankName,
              'account_number': b.accountNumber,
              'account_holder_name': b.accountHolderName,
            },
        },
      };

  static UserProfile decode(Map<String, dynamic> m) {
    String s(Map<String, dynamic> map, String key) => map[key] as String? ?? '';
    final account = Map<String, dynamic>.from(m['account'] as Map);
    final profile = m['profile'] == null ? null : Map<String, dynamic>.from(m['profile'] as Map);
    final address = m['address'] == null ? null : Map<String, dynamic>.from(m['address'] as Map);
    final bank = m['bank'] == null ? null : Map<String, dynamic>.from(m['bank'] as Map);

    return UserProfile(
      userId: s(m, 'user_id'),
      kycStatus: KycStatus.values.byName(s(m, 'kyc_status')),
      accountStatus: AccountStatus.values.byName(s(m, 'account_status')),
      account: AccountInfo(
        name: s(account, 'name'),
        email: s(account, 'email'),
        phoneNumber: s(account, 'phone'),
      ),
      profile: profile == null
          ? null
          : ProfileInfo(
              ktpPhotoUrl: profile['ktp_photo_url'] as String?,
              nik: s(profile, 'nik'),
              fullName: s(profile, 'full_name'),
              gender: s(profile, 'gender'),
              birthPlace: s(profile, 'birth_place'),
              birthDate: s(profile, 'birth_date'),
              occupation: s(profile, 'occupation'),
              nationality: s(profile, 'nationality'),
            ),
      address: address == null
          ? null
          : AddressInfo(
              address: s(address, 'address'),
              rt: s(address, 'rt'),
              rw: s(address, 'rw'),
              provinceId: s(address, 'province_id'),
              cityId: s(address, 'city_id'),
              districtId: s(address, 'district_id'),
              subDistrictId: s(address, 'sub_district_id'),
              province: s(address, 'province'),
              city: s(address, 'city'),
              district: s(address, 'district'),
              subDistrict: s(address, 'sub_district'),
            ),
      bank: bank == null
          ? null
          : BankInfo(
              bankId: s(bank, 'bank_id'),
              bankName: s(bank, 'bank_name'),
              accountNumber: s(bank, 'account_number'),
              accountHolderName: s(bank, 'account_holder_name'),
            ),
    );
  }
}
