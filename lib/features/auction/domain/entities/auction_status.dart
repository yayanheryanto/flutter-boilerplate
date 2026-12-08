/// Status lelang dari server (dihitung dari jam server, bukan jam HP).
///
/// - `live` → Sedang Berlangsung, tombol Ikut Lelang aktif
/// - `upcoming` → Akan Datang, tombol "Belum Dimulai"
/// - `ended` → selesai, tombol "Lelang Selesai" (tidak muncul di daftar)
enum AuctionStatus {
  live,
  upcoming,
  ended;

  static AuctionStatus parse(Object? value) => switch (value?.toString()) {
        'live' => AuctionStatus.live,
        'ended' => AuctionStatus.ended,
        _ => AuctionStatus.upcoming,
      };
}
