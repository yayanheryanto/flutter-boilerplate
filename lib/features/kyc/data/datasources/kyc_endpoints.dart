/// Path endpoint verifikasi akun (KYC). Saat backend siap cukup ubah di sini.
abstract final class KycEndpoints {
  /// OCR foto e-KTP (base64) → data KTP untuk mengisi form verifikasi —
  /// backend asli.
  static const String ktpOcr = '/auth/ocr-ktp';

  /// Cek rekening bank (inquiry) → nama pemilik rekening.
  static const String bankInquiry = '/kyc/bank/inquiry';

  /// Daftar bank untuk pilihan di halaman Informasi Data Bank — backend
  /// asli.
  static const String banks = '/master/banks';

  /// Wilayah untuk alamat domisili (dropdown bertingkat) — backend asli.
  static const String provinces = '/profile/provinces';

  /// Query `province_id`.
  static const String cities = '/profile/cities';

  /// Kecamatan; query `city_id`.
  static const String districts = '/profile/districts';

  /// Kelurahan; query `district_id`.
  static const String subdistricts = '/profile/subdistricts';

  /// Kirim semua data verifikasi akun (langkah Review) — backend asli.
  static const String submit = '/profile/verify-data';
}
