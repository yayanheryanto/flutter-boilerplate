/// Endpoint fitur NPL (path relatif terhadap base URL).
abstract final class NplEndpoints {
  /// Harga NPL, lokasi (cabang) & jadwal lelang untuk satu jenis produk.
  static const String product = '/npl/products/{product_id}';

  /// Metode pembayaran yang tersedia.
  static const String paymentMethods = '/payment-methods';

  /// `POST`: membuat pesanan NPL (status `pending` + tagihan VA).
  /// `GET ?status=pending`: daftar tagihan (tab Tagihan).
  static const String orders = '/npl/orders';

  /// Detail pesanan; nomor NPL terisi setelah `paid`.
  static const String orderDetail = '/npl/orders/{order_id}';

  /// Nomor NPL milik pengguna; `?status=active` untuk tab NPL Aktif.
  static const String numbers = '/npl/numbers';
}
