/// Nilai `code` pada respons error endpoint KYC.
abstract final class KycErrorCodes {
  /// OCR / submit: NIK pada KTP sudah dipakai untuk verifikasi akun (HTTP 409).
  static const String ktpAlreadyUsed = 'KTP_ALREADY_USED';

  /// Cek rekening: rekening tidak ditemukan (HTTP 404).
  static const String bankAccountNotFound = 'BANK_ACCOUNT_NOT_FOUND';
}
