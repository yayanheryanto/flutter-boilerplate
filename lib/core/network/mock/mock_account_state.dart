import 'package:emas/core/network/mock/mock_api.dart';

/// Status akun bersama antar mock fitur (auth, KYC, profil), agar perubahan di
/// satu fitur (mis. submit KYC) terlihat di fitur lain (`GET /profile`).
///
/// Hanya untuk mock; disimpan di memori (kembali semula saat aplikasi ditutup).
abstract final class MockAccountState {
  /// Setelah submit KYC, status `pending` otomatis menjadi `verified` setelah
  /// jeda ini — meniru admin menyetujui verifikasi.
  static const Duration autoApproveAfter = Duration(minutes: 1);

  /// Akun yang dibekukan setelah login (login tetap berhasil; fitur lelang
  /// diblok). Akun yang dibekukan sebelum login ditolak di `/auth/login`.
  static final Set<String> _suspended = {'usr_verified_suspended'};

  static final Map<String, String> _kycStatus = {
    'usr_verified': 'verified',
    'usr_verified_suspended': 'verified',
    // Tanpa _pendingSince → tetap pending (tidak disetujui otomatis).
    'usr_kyc_pending': 'pending',
    'usr_kyc_rejected': 'rejected',
  };
  static final Map<String, String> _rejectionReason = {
    'usr_kyc_rejected': 'Foto KTP buram sehingga NIK tidak terbaca. Silakan foto ulang KTP Anda dengan pencahayaan yang cukup.',
  };
  static final Map<String, DateTime> _pendingSince = {};
  static final Map<String, Map<String, dynamic>> _kycData = {
    'usr_kyc_pending': {
      'id': '3174015503950007',
      'name': 'TESTING',
      'gender': 'PEREMPUAN',
      'pob': 'BANDUNG',
      'dob': '07-08-1996',
      'work': 'KARYAWAN SWASTA',
      'nationality': 'WNI',
      'address': 'JL. SUDIRMAN NO. 5',
      'neighborhood_unit': '003',
      'community_unit': '004',
      'province': 'JAWA BARAT',
      'city': 'BANDUNG',
      'district': 'COBLONG',
      'village': 'DAGO',
      'bank_code': '002',
      'bank_name': 'BANK BRI',
      'bank_account': '1234567890',
      'bank_account_name': 'TESTING',
    },
  };

  /// `unverified` | `pending` | `verified` | `rejected`.
  static String kycStatusOf(String userId) {
    final since = _pendingSince[userId];
    if (_kycStatus[userId] == 'pending' && since != null && DateTime.now().difference(since) >= autoApproveAfter) {
      _kycStatus[userId] = 'verified';
      _pendingSince.remove(userId);
    }
    return _kycStatus[userId] ?? 'unverified';
  }

  /// `active` | `suspended`.
  static String accountStatusOf(String userId) => _suspended.contains(userId) ? 'suspended' : 'active';

  /// Alasan penolakan bila status `rejected`.
  static String? kycRejectionReasonOf(String userId) =>
      kycStatusOf(userId) == 'rejected' ? _rejectionReason[userId] : null;

  /// Dipanggil mock submit KYC yang berhasil (termasuk verifikasi ulang
  /// setelah ditolak); [data] = body submit.
  static void markKycPending(String userId, Map<String, dynamic> data) {
    _kycStatus[userId] = 'pending';
    _rejectionReason.remove(userId);
    _pendingSince[userId] = DateTime.now();
    _kycData[userId] = Map.of(data)..remove('ktp_image_base64');
  }

  /// Body submit KYC terakhir milik [userId] (tanpa foto); `null` bila belum.
  static Map<String, dynamic>? kycDataOf(String userId) => _kycData[userId];

  /// User yang login, dibaca dari access token mock
  /// (`Bearer mock-access-<user_id>-<timestamp>`, dibuat `AuthMockApi`).
  static String? userIdFrom(MockRequest req) {
    final match = RegExp(r'mock-access-(.+)-\d+$').firstMatch(req.header('Authorization') ?? '');
    return match?.group(1);
  }
}
