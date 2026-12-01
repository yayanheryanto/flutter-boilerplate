import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/profile/data/datasources/profile_endpoints.dart';

/// Backend palsu profil. Dipakai selama `AppConfig.useMock`.
///
/// `GET /profile` — user dibaca dari token mock (`mock-access-<user_id>-…`,
/// dibuat `AuthMockApi` saat login):
/// - `usr_verified` (HP `081222222222`) → profil lengkap: KTP, alamat, bank
/// - `usr_demo` (HP `081234567890`) & user lain → hanya data akun;
///   `ktp`/`address`/`bank` `null` karena belum verifikasi akun
/// - tanpa token → 401
class ProfileMockApi {
  static const Map<String, dynamic> verifiedProfile = {
    'user_id': 'usr_verified',
    'name': 'John Doe',
    'email': 'test@gmail.com',
    'phone': '081222222222',
    'is_account_verified': true,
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
  };

  List<MockRoute> get routes => [
        MockRoute.get(ProfileEndpoints.profile, _getProfile),
      ];

  /// `Bearer mock-access-usr_demo-1733040000000` → `usr_demo`.
  static String? _userIdFrom(MockRequest req) {
    final match = RegExp(r'mock-access-(.+)-\d+$').firstMatch(req.header('Authorization') ?? '');
    return match?.group(1);
  }

  MockResponse _getProfile(MockRequest req) {
    final userId = _userIdFrom(req);
    if (userId == null) {
      return MockResponse.error(401, 'Sesi berakhir, silakan login kembali');
    }
    if (userId == verifiedProfile['user_id']) {
      return const MockResponse.ok(verifiedProfile, delay: Duration(milliseconds: 600));
    }

    final account = _accounts[userId] ?? const {'name': 'Pengguna Baru', 'email': '', 'phone': ''};
    return MockResponse.ok(
      {
        'user_id': userId,
        ...account,
        'is_account_verified': false,
        'registered_as': null,
        'ktp': null,
        'address': null,
        'bank': null,
      },
      delay: const Duration(milliseconds: 600),
    );
  }
}
