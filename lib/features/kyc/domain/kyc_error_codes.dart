/// Nilai `code` pada respons error endpoint KYC.
abstract final class KycErrorCodes {
  /// OCR: foto KTP buram / bukan KTP / tidak terbaca (HTTP 422).
  static const String ktpNotReadable = 'KTP_NOT_READABLE';

  /// Cek rekening gagal: respons 200 dengan `rc` selain `"00"` (mis.
  /// rekening tidak ditemukan). Pesan diambil dari `rcdesc`.
  static const String bankInquiryFailed = 'BANK_INQUIRY_FAILED';
}
