import 'dart:convert';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';

/// Backend palsu verifikasi akun (KYC). Dipakai selama `AppConfig.useMock`.
///
/// `POST /kyc/ktp/ocr` — body `{ "image_base64": "..." }`:
/// - base64 kosong / tidak valid → 422 `errors.image_base64`
/// - gambar < [minImageBytes] (mis. screenshot kecil) → 422
///   `KTP_NOT_READABLE` "Foto KTP tidak terbaca…"
/// - selain itu → 200 data KTP contoh ([sampleKtp]) setelah jeda 1,5 detik
///   (meniru proses OCR)
class KycMockApi {
  /// Ukuran minimal foto (byte setelah decode) agar dianggap terbaca.
  static const int minImageBytes = 20 * 1024;

  static const Map<String, dynamic> sampleKtp = {
    'reff_no': '23112101101700576203991',
    'name': 'John Doe',
    'id': '3174015503950001',
    'pob': 'PT Mega Finance',
    'dob': '15-03-1995',
    'gender': 'PEREMPUAN',
    'address': 'PT Mega Finance',
    'neighborhood_unit': '002',
    'community_unit': '007',
    'village': 'UTARA',
    'district': 'YORAN BARU',
    'religion': 'ISLAM',
    'marital_status': 'BELUM KAWIN',
    'work': 'PELAJAR/MAHASISWA',
    'city': 'JAKARTA SELATAN',
    'province': 'DKI Jakarta',
    'nationality': 'WNI',
  };

  List<MockRoute> get routes => [
        MockRoute.post(KycEndpoints.ktpOcr, _scanKtp),
      ];

  MockResponse _scanKtp(MockRequest req) {
    final raw = (req.body['image_base64'] as String? ?? '').trim();

    List<int>? bytes;
    if (raw.isNotEmpty) {
      try {
        bytes = base64.decode(raw);
      } on FormatException {
        bytes = null;
      }
    }
    if (bytes == null || bytes.isEmpty) {
      return MockResponse.error(
        422,
        'Foto KTP wajib dilampirkan',
        errors: {
          'image_base64': ['Foto KTP tidak valid'],
        },
      );
    }
    if (bytes.length < minImageBytes) {
      return MockResponse.error(
        422,
        'Foto KTP tidak terbaca. Pastikan foto jelas, tidak buram, dan seluruh KTP terlihat.',
        code: 'KTP_NOT_READABLE',
      );
    }

    return const MockResponse.ok(sampleKtp, delay: Duration(milliseconds: 1500));
  }
}
