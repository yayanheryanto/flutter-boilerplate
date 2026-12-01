import 'dart:convert';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';

/// Backend palsu verifikasi akun (KYC). Dipakai selama `AppConfig.useMock`.
///
/// `POST /kyc/ktp/ocr` — body `{ "image_base64": "..." }`:
/// - base64 kosong / tidak valid → 422 `errors.image_base64`
/// - gambar < [minImageBytes] (mis. screenshot kecil) → 422
///   `KTP_NOT_READABLE` "Foto KTP tidak terbaca…"
/// - selain itu → 200 data KTP contoh ([sampleKtp]) setelah jeda 1,5 detik
///   (meniru proses OCR)
///
/// `POST /kyc/bank/inquiry` — body `{ "nik", "bank_code", "bank_account" }`:
/// - format tidak valid → 422 `errors.*`
/// - rekening [notFoundAccount] → 200 `rc: "14"` "Rekening tidak ditemukan"
/// - rekening [serverErrorAccount] → 500
/// - selain itu → 200 `rc: "00"`, `customername` "Jane Doe" ([sampleBankInquiry])
class KycMockApi {
  static const notFoundAccount = '0000000000';
  static const serverErrorAccount = '9999999999';

  static const Map<String, dynamic> sampleBankInquiry = {
    'trxid': 'BJC340060020230619221731',
    'trxdate': '2023-06-19 22:30:56',
    'partnerid': 'MF',
    'productid': '002',
    'customerid': '34040764',
    'extendinfo': '{\\\"orderid\\\" => 5537592,\\\"bankCode\\\" => \\\"002\\\",'
        '\\\"bankAccount\\\" => \\\"111\\\",\\\"amountTransfer\\\" => \\\"12000\\\",'
        '\\\"purpose\\\" => \\\"CEK REKENING\\\",\\\"senderId\\\" => \\\"34040764\\\",'
        '\\\"senderName\\\" => \\\"BLINK\\\"}',
    'customername': 'Jane Doe',
    'totalamount': '',
    'additionaldata_new': '',
    'rc': '00',
    'rcdesc': 'Sukses',
    'trackingref': 'MF20230608130746',
    'terminalid': 'IDS1',
    'signature': 'c3ee41ff6f6ed75189d2f850ac67647e355db15f',
  };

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
        MockRoute.post(KycEndpoints.bankInquiry, _inquireBank),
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
      );
    }
    return const MockResponse.ok(sampleBankInquiry, delay: Duration(milliseconds: 1200));
  }
}
