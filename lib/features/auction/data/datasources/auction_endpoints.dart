/// Endpoint fitur lelang (path relatif terhadap base URL).
abstract final class AuctionEndpoints {
  /// Daftar lelang. Query `product_id` (opsional): `MM4` mobil, `MM2` motor.
  static const String auctions = '/auctions';

  /// Detail lelang.
  static const String auctionDetail = '/auctions/{auction_id}';

  /// Verifikasi Nomor Peserta Lelang sebelum masuk live auction.
  static const String nplVerify = '/auctions/{auction_id}/npl/verify';
}
