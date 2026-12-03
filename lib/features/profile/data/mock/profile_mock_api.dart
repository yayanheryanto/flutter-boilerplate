import 'package:emas/core/network/mock/mock_account_state.dart';
import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/profile/data/datasources/profile_endpoints.dart';

/// Backend palsu profil. Dipakai selama `AppConfig.useMock`.
///
/// `GET /profile` — user dibaca dari token mock (`mock-access-<user_id>-…`,
/// dibuat `AuthMockApi` saat login). `kyc_status` dari [MockAccountState]:
/// - `usr_verified` (HP `081222222222`) → `verified`, profil lengkap
/// - `usr_demo` (HP `081234567890`) & user lain → `unverified`, hanya data
///   akun (`ktp`/`address`/`bank` `null`)
/// - `usr_kyc_rejected` (HP `081244444444`) → `rejected` + alasan; verifikasi
///   ulang → `pending`
/// - setelah submit KYC → `pending` (KTP/alamat/bank dari data submit), lalu
///   otomatis `verified` setelah [MockAccountState.autoApproveAfter]
/// - `usr_verified_suspended` (HP `081255555555`) → `verified` +
///   `account_status` suspended (menu lelang diblok)
/// - `usr_kyc_pending` (HP `081266666666`) → `pending` tetap (tidak disetujui
///   otomatis), KTP/alamat/bank dari data contoh
/// - tanpa token → 401
class ProfileMockApi {
  static const Map<String, dynamic> verifiedProfile = {
    'user_id': 'usr_verified',
    'name': 'John Doe',
    'email': 'test@gmail.com',
    'phone': '081222222222',
    'account_status': 'active',
    'kyc_status': 'verified',
    'kyc_rejection_reason': null,
    'registered_as': 'personal',
    'ktp': {
      'photo_url': null,
      'id': '3174015503950001',
      'name': 'JOHN DOE',
      'gender': 'LAKI-LAKI',
      'pob': 'JAKARTA',
      'dob': '15-03-1995',
      'work': 'KARYAWAN SWASTA',
      'nationality': 'WNI',
    },
    'address': {
      'address': 'JL. MERDEKA NO. 10',
      'neighborhood_unit': '002',
      'community_unit': '007',
      'province': 'DKI JAKARTA',
      'city': 'JAKARTA SELATAN',
      'district': 'SETIABUDI',
      'village': 'KARET',
    },
    'bank': {
      'bank_code': '009',
      'bank_name': 'BANK BNI',
      'bank_account': '8760673566',
      'bank_account_name': 'JOHN DOE',
    },
  };

  /// Data akun user demo lain (belum verifikasi akun), key = user_id.
  static const Map<String, Map<String, String>> _accounts = {
    'usr_demo': {'name': 'Pengguna Demo', 'email': 'demo@emas.id', 'phone': '081234567890'},
    'usr_unverified': {'name': 'Belum Verifikasi', 'email': 'belum@emas.id', 'phone': '081211111111'},
    'usr_suspended': {'name': 'Akun Dibekukan', 'email': 'beku@emas.id', 'phone': '081233333333'},
    'usr_kyc_rejected': {'name': 'Verifikasi Ditolak', 'email': 'ditolak@emas.id', 'phone': '081244444444'},
    'usr_verified_suspended': {'name': 'Terverifikasi Dibekukan', 'email': 'beku.verified@emas.id', 'phone': '081255555555'},
    'usr_kyc_pending': {'name': 'Verifikasi Diproses', 'email': 'diproses@emas.id', 'phone': '081266666666'},
  };

  List<MockRoute> get routes => [
        MockRoute.get(ProfileEndpoints.profile, _getProfile),
      ];

  MockResponse _getProfile(MockRequest req) {
    final userId = MockAccountState.userIdFrom(req);
    if (userId == null) {
      return MockResponse.error(401, 'Sesi berakhir, silakan login kembali');
    }
    final status = MockAccountState.kycStatusOf(userId);
    if (userId == verifiedProfile['user_id']) {
      return MockResponse.ok(
        {...verifiedProfile, 'kyc_status': status, 'account_status': MockAccountState.accountStatusOf(userId)},
        delay: const Duration(milliseconds: 600),
      );
    }

    final account = _accounts[userId] ?? const {'name': 'Pengguna Baru', 'email': '', 'phone': ''};

    // Akun terverifikasi lain tanpa data submit → pakai data KTP contoh.
    if (status == 'verified' && MockAccountState.kycDataOf(userId) == null) {
      return MockResponse.ok(
        {
          ...verifiedProfile,
          'user_id': userId,
          ...account,
          'account_status': MockAccountState.accountStatusOf(userId),
        },
        delay: const Duration(milliseconds: 600),
      );
    }

    final kyc = MockAccountState.kycDataOf(userId);
    return MockResponse.ok(
      {
        'user_id': userId,
        ...account,
        'account_status': MockAccountState.accountStatusOf(userId),
        'kyc_status': status,
        'kyc_rejection_reason': MockAccountState.kycRejectionReasonOf(userId),
        'registered_as': kyc == null ? null : 'personal',
        'ktp': kyc == null
            ? null
            : {
                'photo_url': null,
                for (final k in ['id', 'name', 'gender', 'pob', 'dob', 'work', 'nationality']) k: kyc[k],
              },
        'address': kyc == null
            ? null
            : {
                for (final k in ['address', 'neighborhood_unit', 'community_unit', 'province', 'city', 'district', 'village'])
                  k: kyc[k],
              },
        'bank': kyc == null
            ? null
            : {for (final k in ['bank_code', 'bank_name', 'bank_account', 'bank_account_name']) k: kyc[k]},
      },
      delay: const Duration(milliseconds: 600),
    );
  }
}
