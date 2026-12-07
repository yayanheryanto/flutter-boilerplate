/// Endpoint fitur lelang (path relatif terhadap base URL).
abstract final class AuctionEndpoints {
  /// Daftar lelang. Query `product_id` (opsional): `MM4` mobil, `MM2` motor.
  static const String auctions = '/auctions';
}
