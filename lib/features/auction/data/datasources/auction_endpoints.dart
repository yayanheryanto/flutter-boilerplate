/// Endpoint fitur lelang (path relatif terhadap base URL).
abstract final class AuctionEndpoints {
  /// Daftar lelang. Query `product_id` (opsional): `MM4` mobil, `MM2` motor.
  static const String auctions = '/auctions';

  /// Detail lelang.
  static const String auctionDetail = '/auctions/{auction_id}';

  /// Jadwal sesi lelang (halaman Ikut Lelang). Query `product_id` wajib.
  static const String auctionSessions = '/auction-sessions';
}
