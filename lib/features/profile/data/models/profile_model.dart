import 'package:intl/intl.dart';

import 'package:emas/features/profile/domain/entities/profile_settings.dart';

/// Isi `response` dari `GET ProfileEndpoints.profile` (`/auth/me`).
///
/// `status` — satu-satunya sumber status akun & verifikasi:
/// - `active`: sudah terverifikasi
/// - `pending_verification`: belum verifikasi (nilai lain/kosong dianggap sama)
/// - `suspended`: dibekukan
///
/// Data verifikasi (`profile_id` ke bawah) kosong bila belum verifikasi. Nama
/// & format field sama dengan submit verifikasi (`KycSubmitRequestModel`).
/// Wilayah & bank hanya id; namanya dilengkapi `GetProfileSettingsUseCase`.
///
/// ```json
/// {
///   "user_id": "usr_188a…",
///   "name": "JOHN DOE",
///   "phone": "081222222222",
///   "email": "test@gmail.com",
///   "status": "active",
///   "photo_url": null,
///   "created_at": "2026-12-24T02:44:40.510",
///   "profile_id": "01a2a5ef-…",
///   "full_name": "JOHN DOE",
///   "birth_place": "SURABAYA",
///   "birth_date": "1990-01-01",
///   "gender": "L",
///   "occupation": "KARYAWAN SWASTA",
///   "citizenship": "WNI",
///   "full_address": "JL. CONTOH NO. 1",
///   "rt": "001",
///   "rw": "002",
///   "province_id": "32",
///   "city_id": "3273",
///   "district_id": "327301",
///   "subdistrict_id": "3273011002",
///   "bank_id": "009",
///   "bank_account_holder_name": "JOHN DOE",
///   "ktp_image_path": "/2026/12/…/FOTO_KTP_….png",
///   "is_complete": true,
///   "next_step": "complete"
/// }
/// ```
/// `nik` & `bank_account_number` belum dikirim backend; ditampilkan begitu ada.
class ProfileModel {
  final Map<String, dynamic> json;

  const ProfileModel(this.json);

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(json);

  Map<String, dynamic> toJson() => json;

  String get userId => _str(json, 'user_id');

  String get _status => _str(json, 'status').toLowerCase();

  /// Salinan dengan `status` sesuai [kycStatus] (untuk memperbarui cache
  /// lokal). Akun yang dibekukan tetap `suspended`.
  ProfileModel withKycStatus(KycStatus kycStatus) {
    if (_status == 'suspended') return this;
    return ProfileModel({
      ...json,
      'status': switch (kycStatus) {
        KycStatus.verified => 'active',
        KycStatus.unverified => 'pending_verification',
      },
    });
  }

  static final DateFormat _displayDate = DateFormat('d MMMM yyyy', 'id_ID');

  static String _str(Map<String, dynamic>? m, String key) => (m?[key]?.toString() ?? '').trim();

  /// Nilai pertama yang tidak kosong dari [keys].
  static String _first(Map<String, dynamic> m, List<String> keys) {
    for (final key in keys) {
      final value = _str(m, key);
      if (value.isNotEmpty && value != 'null') return value;
    }
    return '';
  }

  /// `YYYY-MM-DD` → "15 Maret 1995"; format lain dikembalikan apa adanya.
  static String _formatBirthDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return value;
    final date = DateTime.tryParse(value);
    return date == null ? value : _displayDate.format(date);
  }

  static String _gender(String value) => switch (value.toUpperCase()) {
        'L' => 'Laki-laki',
        'P' => 'Perempuan',
        _ => value,
      };

  /// Hanya URL lengkap yang bisa ditampilkan; path relatif → `null`
  /// (placeholder).
  // TODO(api): susun URL dari `ktp_image_path` begitu alamat file diketahui.
  static String? _imageUrl(String value) =>
      value.startsWith('http://') || value.startsWith('https://') ? value : null;

  static String _registeredAs(String value) => switch (value.toLowerCase()) {
        'personal' => 'Personal',
        'company' => 'Perusahaan',
        _ => value,
      };

  UserProfile toEntity() {
    final hasKycData = _str(json, 'profile_id').isNotEmpty;
    final provinceId = _str(json, 'province_id');
    final fullAddress = _str(json, 'full_address');
    final bankId = _str(json, 'bank_id');

    return UserProfile(
      account: AccountInfo(
        name: _first(json, const ['name', 'display_name', 'full_name']),
        email: _str(json, 'email'),
        phoneNumber: _first(json, const ['phone', 'phone_number']),
      ),
      userId: _str(json, 'user_id'),
      // `suspended` tidak dianggap belum verifikasi, agar akun yang dibekukan
      // tidak diminta verifikasi; menu lelang diblok lewat accountStatus.
      kycStatus: switch (_status) {
        'active' || 'suspended' => KycStatus.verified,
        _ => KycStatus.unverified,
      },
      accountStatus: _status == 'suspended' ? AccountStatus.suspended : AccountStatus.active,
      profile: !hasKycData
          ? null
          : ProfileInfo(
              registeredAs: _registeredAs(_str(json, 'registered_as')),
              ktpPhotoUrl: _imageUrl(_str(json, 'ktp_image_path')),
              nik: _str(json, 'nik'),
              fullName: _str(json, 'full_name'),
              gender: _gender(_str(json, 'gender')),
              birthPlace: _str(json, 'birth_place'),
              birthDate: _formatBirthDate(_str(json, 'birth_date')),
              occupation: _str(json, 'occupation'),
              nationality: _str(json, 'citizenship'),
            ),
      address: fullAddress.isEmpty && provinceId.isEmpty
          ? null
          : AddressInfo(
              address: fullAddress,
              rt: _str(json, 'rt'),
              rw: _str(json, 'rw'),
              provinceId: provinceId,
              cityId: _str(json, 'city_id'),
              districtId: _str(json, 'district_id'),
              subDistrictId: _str(json, 'subdistrict_id'),
            ),
      bank: bankId.isEmpty
          ? null
          : BankInfo(
              bankCode: bankId,
              accountNumber: _str(json, 'bank_account_number'),
              accountHolderName: _str(json, 'bank_account_holder_name'),
            ),
    );
  }
}
