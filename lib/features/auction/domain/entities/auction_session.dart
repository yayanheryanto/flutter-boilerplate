import 'package:equatable/equatable.dart';

/// Status sesi lelang, dihitung server dari jam server (bukan jam HP).
enum AuctionSessionStatus { live, upcoming }

/// Satu sesi/jadwal lelang di halaman Ikut Lelang (`GET /auction-sessions`).
///
/// Berbeda dengan `AuctionListItem` (satu unit barang): satu sesi adalah
/// acara lelang di satu cabang pada jam tertentu, berisi banyak unit.
class AuctionSession extends Equatable {
  final String id;
  final String productId;

  /// Nama jenis produk untuk tampilan, mis. "Mobil".
  final String productName;
  final String branchCode;
  final String branchName;
  final DateTime startAt;
  final DateTime endAt;
  final AuctionSessionStatus status;

  const AuctionSession({
    required this.id,
    required this.productId,
    required this.productName,
    required this.branchCode,
    required this.branchName,
    required this.startAt,
    required this.endAt,
    required this.status,
  });

  bool get isLive => status == AuctionSessionStatus.live;

  @override
  List<Object?> get props => [id, productId, productName, branchCode, branchName, startAt, endAt, status];
}
