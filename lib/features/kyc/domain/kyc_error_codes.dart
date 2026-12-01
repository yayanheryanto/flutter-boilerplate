/// Nilai `code` pada respons error endpoint KYC.
abstract final class KycErrorCodes {
  /// OCR: foto KTP buram / bukan KTP / tidak terbaca (HTTP 422).
  static const String ktpNotReadable = 'KTP_NOT_READABLE';

  /// Cek rekening: rekening tidak ditemukan (HTTP 404).
  static const String bankAccountNotFound = 'BANK_ACCOUNT_NOT_FOUND';
}
