import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';
import 'package:emas/features/kyc/data/mock/kyc_mock_banks.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';

/// Backend palsu verifikasi akun (KYC). Dipakai selama `AppConfig.useMock`.
///
/// `POST /kyc/bank/inquiry` — body `{ "nik", "bank_code", "bank_account" }`:
/// - format tidak valid → 422 `errors.*`
/// - rekening [notFoundAccount] → 404 `BANK_ACCOUNT_NOT_FOUND`
/// - rekening [serverErrorAccount] → 500
/// - selain itu → 200, `customername` "Jane Doe" ([sampleBankInquiry])
///
/// `GET /kyc/banks` → 200 daftar bank ([kycMockBanks], 37 bank).
///
/// OCR KTP (`POST /auth/ocr-ktp`), wilayah (`GET /profile/provinces` dst.) &
/// submit verifikasi
/// (`POST /profile/verify-data`) langsung ke backend asli.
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

  List<MockRoute> get routes => [
        MockRoute.post(KycEndpoints.bankInquiry, _inquireBank),
        MockRoute.get(KycEndpoints.banks, (_) => const MockResponse.ok(kycMockBanks)),
      ];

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
