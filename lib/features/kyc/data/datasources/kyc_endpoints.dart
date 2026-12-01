/// Path endpoint verifikasi akun (KYC). Saat backend siap cukup ubah di sini.
abstract final class KycEndpoints {
  /// OCR foto e-KTP (base64) → data KTP untuk mengisi form verifikasi.
  static const String ktpOcr = '/kyc/ktp/ocr';

  /// Cek rekening bank (inquiry) → nama pemilik rekening.
  static const String bankInquiry = '/kyc/bank/inquiry';

  /// Daftar bank untuk pilihan di halaman Informasi Data Bank.
  static const String banks = '/kyc/banks';

  /// Kirim semua data verifikasi akun (langkah Review).
  static const String submit = '/kyc/submit';
}
