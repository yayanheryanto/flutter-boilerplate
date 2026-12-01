import 'package:intl/intl.dart';

import 'package:emas/features/profile/domain/entities/profile_settings.dart';

/// Isi `response` dari `GET ProfileEndpoints.profile`.
///
/// Nama & format field KTP/alamat sama dengan OCR KTP dan submit verifikasi
/// (`dob` DD-MM-YYYY, `gender` LAKI-LAKI/PEREMPUAN, `neighborhood_unit` = RT,
/// `community_unit` = RW). `ktp`, `address`, `bank` bernilai `null` bila akun
/// belum verifikasi.
///
/// ```json
/// {
///   "user_id": "usr_verified",
///   "name": "John Doe",
///   "email": "test@gmail.com",
///   "phone": "081222222222",
///   "is_account_verified": true,
///   "registered_as": "personal",
///   "ktp": {
///     "photo_url": null,
///     "id": "3174015503950001",
///     "name": "John Doe",
///     "gender": "LAKI-LAKI",
///     "pob": "JAKARTA",
///     "dob": "15-03-1995",
///     "work": "KARYAWAN SWASTA",
///     "nationality": "WNI"
///   },
///   "address": {
///     "address": "JL. CONTOH NO. 1",
///     "neighborhood_unit": "002",
///     "community_unit": "007",
///     "province": "DKI JAKARTA",
///     "city": "JAKARTA SELATAN",
///     "district": "SETIABUDI",
///     "village": "KARET"
///   },
///   "bank": {
///     "bank_code": "009",
///     "bank_name": "BANK BNI",
///     "bank_account": "8760673566",
///     "bank_account_name": "John Doe"
///   }
/// }
/// ```
class ProfileModel {
  final Map<String, dynamic> json;

  const ProfileModel(this.json);

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(json);

  Map<String, dynamic> toJson() => json;

  static final DateFormat _displayDate = DateFormat('d MMMM yyyy', 'id_ID');

  static String _str(Map<String, dynamic>? m, String key) => (m?[key]?.toString() ?? '').trim();

  static Map<String, dynamic>? _obj(Object? v) => v is Map<String, dynamic> ? v : null;

  /// `DD-MM-YYYY` → "15 Maret 1995"; format lain dikembalikan apa adanya.
  static String _formatDob(String value) {
    final m = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(value);
    if (m == null) return value;
    final date = DateTime(int.parse(m.group(3)!), int.parse(m.group(2)!), int.parse(m.group(1)!));
    return _displayDate.format(date);
  }

  static String _gender(String value) => switch (value.toUpperCase()) {
        'LAKI-LAKI' => 'Laki-laki',
        'PEREMPUAN' => 'Perempuan',
        _ => value,
      };

  static String _registeredAs(String value) => switch (value.toLowerCase()) {
        'personal' => 'Personal',
        'company' => 'Perusahaan',
        _ => value,
      };

  UserProfile toEntity() {
    final ktp = _obj(json['ktp']);
    final address = _obj(json['address']);
    final bank = _obj(json['bank']);
    final photoUrl = _str(ktp, 'photo_url');

    return UserProfile(
      account: AccountInfo(
        name: _str(json, 'name'),
        email: _str(json, 'email'),
        phoneNumber: _str(json, 'phone'),
      ),
      isAccountVerified: json['is_account_verified'] == true,
      profile: ktp == null
          ? null
          : ProfileInfo(
              registeredAs: _registeredAs(_str(json, 'registered_as')),
              ktpPhotoUrl: photoUrl.isEmpty || photoUrl == 'null' ? null : photoUrl,
              nik: _str(ktp, 'id'),
              fullName: _str(ktp, 'name'),
              gender: _gender(_str(ktp, 'gender')),
              birthPlace: _str(ktp, 'pob'),
              birthDate: _formatDob(_str(ktp, 'dob')),
              occupation: _str(ktp, 'work'),
              nationality: _str(ktp, 'nationality'),
            ),
      address: address == null
          ? null
          : AddressInfo(
              address: _str(address, 'address'),
              rt: _str(address, 'neighborhood_unit'),
              rw: _str(address, 'community_unit'),
              province: _str(address, 'province'),
              city: _str(address, 'city'),
              district: _str(address, 'district'),
              subDistrict: _str(address, 'village'),
            ),
      bank: bank == null
          ? null
          : BankInfo(
              bankName: _str(bank, 'bank_name'),
              accountNumber: _str(bank, 'bank_account'),
              accountHolderName: _str(bank, 'bank_account_name'),
            ),
    );
  }
}
