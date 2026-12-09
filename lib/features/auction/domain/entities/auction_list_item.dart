import 'package:equatable/equatable.dart';

import 'package:emas/features/auction/domain/entities/auction_participation.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';

export 'package:emas/features/auction/domain/entities/auction_participation.dart';

/// Satu lelang (= satu unit) di `GET /auctions`; dipakai daftar lelang dari
/// dashboard maupun tab Ikut Lelang.
class AuctionListItem extends Equatable {
  final String id;

  /// Jenis produk (`MM4` mobil, `MM2` motor).
  final String productId;
  final String name;
  final int price;
  final String location;

  /// Cabang Mega Finance penyelenggara (mis. "Jakarta Selatan").
  final String branchName;

  /// Tanggal & jam mulai lelang, sudah diformat (mis. "12 Des 2026", "10.00").
  final String date;
  final String time;

  /// Jadwal lelang (`start_at` / `end_at`).
  final DateTime? startAt;
  final DateTime? endAt;
  final AuctionStatus status;
  final String? imageUrl;

  /// Waktu lelang ditayangkan (`created_at`); dasar urutan "Terbaru".
  final DateTime? createdAt;

  /// Tawaran user di lelang ini (badge Tertinggi / Disalip, "Lanjutkan Lelang").
  final AuctionParticipation participation;

  const AuctionListItem({
    this.id = '',
    this.productId = '',
    required this.name,
    required this.price,
    required this.location,
    this.branchName = '',
    required this.date,
    required this.time,
    this.startAt,
    this.endAt,
    this.status = AuctionStatus.upcoming,
    this.imageUrl,
    this.createdAt,
    this.participation = AuctionParticipation.none,
  });

  bool get isLive => status == AuctionStatus.live;

  @override
  List<Object?> get props =>
      [id, productId, name, price, location, branchName, date, time, startAt, endAt, status, imageUrl, createdAt, participation];
}
