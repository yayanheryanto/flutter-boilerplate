/// Endpoint fitur pembayaran (path relatif terhadap base URL).
abstract final class PaymentEndpoints {
  /// Detail & status satu tagihan virtual account.
  static const String detail = '/payments/{payment_id}';

  /// **Sandbox/staging saja**: anggap tagihan sudah ditransfer (meniru
  /// "simulate payment" payment gateway). Tidak ada di production.
  static const String simulatePaid = '/payments/{payment_id}/simulate-paid';
}
