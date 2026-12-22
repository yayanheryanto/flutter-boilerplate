/// Path endpoint verifikasi akun (KYC). Saat backend siap cukup ubah di sini.
abstract final class KycEndpoints {
  /// OCR foto e-KTP (base64) → data KTP untuk mengisi form verifikasi.
  static const String ktpOcr = '/kyc/ktp/ocr';

  /// Cek rekening bank (inquiry) → nama pemilik rekening.
  static const String bankInquiry = '/kyc/bank/inquiry';

  /// Daftar bank untuk pilihan di halaman Informasi Data Bank.
  static const String banks = '/kyc/banks';

  /// Wilayah untuk alamat domisili (dropdown bertingkat). Induk wajib,
  /// jadi ditulis di path (satu tingkat nesting per request).
  static const String provinces = '/regions/provinces';

  static const String cities = '/regions/provinces/{province_id}/cities';

  static const String districts = '/regions/cities/{city_id}/districts';

  /// Item berisi `postal_code`.
  static const String villages = '/regions/districts/{district_id}/villages';

  /// Kirim semua data verifikasi akun (langkah Review) — backend asli.
  /// Body masih bentuk aplikasi (`KycSubmitRequestModel`); backend akan
  /// menyesuaikan.
  static const String submit = '/profile/verify-data';
}
