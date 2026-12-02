/// Nilai `code` pada respons error endpoint KYC.
abstract final class KycErrorCodes {
  /// OCR: foto KTP buram / bukan KTP / tidak terbaca (HTTP 422).
  static const String ktpNotReadable = 'KTP_NOT_READABLE';

  /// OCR / submit: NIK pada KTP sudah dipakai untuk verifikasi akun (HTTP 409).
  static const String ktpAlreadyUsed = 'KTP_ALREADY_USED';

  /// Teks popup untuk [ktpAlreadyUsed]; dibakukan di aplikasi agar sama
  /// walaupun `message` dari backend berbeda.
  static const String ktpAlreadyUsedMessage =
      'KTP sudah pernah digunakan. Silakan gunakan KTP lain atau hubungi kantor Mega Finance terdekat.';

  /// Pesan popup untuk failure KYC: teks baku untuk [ktpAlreadyUsed],
  /// selain itu [message] dari server.
  static String messageOf(String? code, String message) =>
      code == ktpAlreadyUsed ? ktpAlreadyUsedMessage : message;

  /// Cek rekening: rekening tidak ditemukan (HTTP 404).
  static const String bankAccountNotFound = 'BANK_ACCOUNT_NOT_FOUND';
}
