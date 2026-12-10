/// Endpoint fitur NPL (path relatif terhadap base URL).
abstract final class NplEndpoints {
  /// Harga NPL, lokasi (cabang) & jadwal lelang untuk satu jenis produk.
  static const String product = '/npl/products/{product_id}';

  /// Metode pembayaran yang tersedia.
  static const String paymentMethods = '/payment-methods';

  /// Membuat pesanan NPL + membayar.
  static const String orders = '/npl/orders';
}
