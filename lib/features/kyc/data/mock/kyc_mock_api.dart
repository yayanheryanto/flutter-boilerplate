import 'dart:convert';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';
import 'package:emas/features/kyc/data/mock/kyc_mock_banks.dart';
import 'package:emas/features/kyc/data/mock/kyc_mock_regions.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';

/// Backend palsu verifikasi akun (KYC). Dipakai selama `AppConfig.useMock`.
///
/// `POST /kyc/ktp/ocr` — body `{ "image_base64": "..." }`:
/// - base64 kosong / tidak valid → 422 `errors.image_base64`
/// - selain itu → 200 data KTP contoh ([sampleKtp]) setelah jeda 1,5 detik
///   (meniru proses OCR)
///
/// `POST /kyc/bank/inquiry` — body `{ "nik", "bank_code", "bank_account" }`:
/// - format tidak valid → 422 `errors.*`
/// - rekening [notFoundAccount] → 404 `BANK_ACCOUNT_NOT_FOUND`
/// - rekening [serverErrorAccount] → 500
/// - selain itu → 200, `customername` "Jane Doe" ([sampleBankInquiry])
///
/// `GET /kyc/banks` → 200 daftar bank ([kycMockBanks], 37 bank).
///
/// `GET /regions/provinces`, `/regions/provinces/{province_id}/cities`,
/// `/regions/cities/{city_id}/districts`,
/// `/regions/districts/{district_id}/villages` → 200 daftar wilayah contoh
/// (`kyc_mock_regions.dart`: DKI Jakarta, Jawa Barat, Banten). Induk tidak
/// dikenal → 404.
///
/// Submit verifikasi (`POST /profile/verify-data`) langsung ke backend asli.
class KycMockApi {
  static const notFoundAccount = '0000000000';
  static const serverErrorAccount = '9999999999';

  static const Map<String, dynamic> sampleBankInquiry = {
    'trxid': 'BJC340060020230619221731',
    'trxdate': '2023-06-19 22:30:56',
    'partnerid': 'MF',
    'productid': '002',
    'customerid': '34040764',
    'extendinfo': '{\\"orderid\\" => 5537592,\\"bankCode\\" => \\"002\\",'
        '\\"bankAccount\\" => \\"111\\",\\"amountTransfer\\" => \\"12000\\",'
        '\\"purpose\\" => \\"CEK REKENING\\",\\"senderId\\" => \\"34040764\\",'
        '\\"senderName\\" => \\"BLINK\\"}',
    'customername': 'Jane Doe',
    'totalamount': '',
    'additionaldata_new': '',
    'rc': '00',
    'rcdesc': 'Sukses',
    'trackingref': 'MF20230608130746',
    'terminalid': 'IDS1',
    'signature': 'c3ee41ff6f6ed75189d2f850ac67647e355db15f',
  };

  static const Map<String, dynamic> sampleKtp = {
    'name': 'John Doe',
    'id': '3174015503950001',
    'pob': 'Jakarta',
    'dob': '15-03-1995',
    'gender': 'PEREMPUAN',
    'address': 'Jl. Pilar Baru',
    'neighborhood_unit': '002',
    'community_unit': '007',
    'village': 'Kedoya',
    'district': 'Kedoya Selatan',
    'religion': 'ISLAM',
    'marital_status': 'BELUM KAWIN',
    'work': 'PELAJAR/MAHASISWA',
    'city': 'Jakarta Barat',
    'province': 'DKI Jakarta',
    'nationality': 'WNI',
  };

  List<MockRoute> get routes => [
        MockRoute.post(KycEndpoints.ktpOcr, _scanKtp),
        MockRoute.post(KycEndpoints.bankInquiry, _inquireBank),
        MockRoute.get(KycEndpoints.banks, (_) => const MockResponse.ok(kycMockBanks)),
        MockRoute.get(KycEndpoints.provinces, (_) => const MockResponse.ok(kycMockProvinces, delay: _regionDelay)),
        MockRoute.get(KycEndpoints.cities, (req) => _regions(req, 'province_id', kycMockCities)),
        MockRoute.get(KycEndpoints.districts, (req) => _regions(req, 'city_id', kycMockDistricts)),
        MockRoute.get(KycEndpoints.villages, (req) => _regions(req, 'district_id', kycMockVillages)),
      ];

  static const _regionDelay = Duration(milliseconds: 400);

  /// Wilayah anak dari induk di path param [param]; induk tidak dikenal → 404.
  static MockResponse _regions(MockRequest req, String param, Map<String, List<Map<String, String>>> source) {
    final children = source[req.pathParams[param]];
    if (children == null) {
      return MockResponse.error(404, 'Wilayah tidak ditemukan', delay: _regionDelay);
    }
    return MockResponse.ok(children, delay: _regionDelay);
  }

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

    return const MockResponse.ok(sampleKtp, delay: Duration(milliseconds: 1500));
  }

  MockResponse _inquireBank(MockRequest req) {
    final nik = (req.body['nik'] as String? ?? '').trim();
    final bankCode = (req.body['bank_code'] as String? ?? '').trim();
    final account = (req.body['bank_account'] as String? ?? '').trim();

    final errors = <String, List<String>>{
      if (!RegExp(r'^\d{16}$').hasMatch(nik)) 'nik': ['NIK harus 16 digit'],
      if (!RegExp(r'^\d{3}$').hasMatch(bankCode)) 'bank_code': ['Kode bank tidak valid'],
      if (!RegExp(r'^\d{6,20}$').hasMatch(account)) 'bank_account': ['Nomor rekening tidak valid'],
    };
    if (errors.isNotEmpty) {
      return MockResponse.error(422, errors.values.first.first, errors: errors);
    }
    if (account == serverErrorAccount) {
      return MockResponse.error(500, 'Terjadi kesalahan pada server');
    }
    if (account == notFoundAccount) {
      return MockResponse.error(
        404,
        'Rekening tidak ditemukan. Periksa kembali bank dan nomor rekening.',
        code: KycErrorCodes.bankAccountNotFound,
        // Jeda sama dengan cek rekening sukses agar loading terlihat.
        delay: const Duration(milliseconds: 1200),
      );
    }
    return const MockResponse.ok(sampleBankInquiry, delay: Duration(milliseconds: 1200));
  }
}
