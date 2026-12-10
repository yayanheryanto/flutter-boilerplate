/// Endpoint fitur pembayaran (path relatif terhadap base URL).
abstract final class PaymentEndpoints {
  /// Detail & status satu tagihan virtual account.
  static const String detail = '/payments/{payment_id}';
}
