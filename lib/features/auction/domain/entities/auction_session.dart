import 'package:equatable/equatable.dart';

/// Status sesi lelang, dihitung server dari jam server (bukan jam HP).
enum AuctionSessionStatus { live, upcoming }

/// Satu sesi/jadwal lelang di halaman Ikut Lelang (`GET /auction-sessions`).
///
/// Berbeda dengan `AuctionListItem` (satu unit barang): satu sesi adalah
/// acara lelang di satu cabang pada jam tertentu, berisi banyak unit.
class AuctionSession extends Equatable {
  final String id;

  /// Lelang yang dibuka saat kartu diklik (`/auction-detail/{auction_id}`).
  final String auctionId;
  final String productId;

  /// Nama jenis produk untuk tampilan, mis. "Mobil".
  final String productName;
  final String branchCode;
  final String branchName;
  final DateTime startAt;
  final DateTime endAt;
  final AuctionSessionStatus status;

  /// Thumbnail kartu; `null` → ikon kategori.
  final String? imageUrl;

  const AuctionSession({
    required this.id,
    required this.auctionId,
    required this.productId,
    required this.productName,
    required this.branchCode,
    required this.branchName,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.imageUrl,
  });

  bool get isLive => status == AuctionSessionStatus.live;

  @override
  List<Object?> get props => [id, auctionId, productId, productName, branchCode, branchName, startAt, endAt, status, imageUrl];
}
