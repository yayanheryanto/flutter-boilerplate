import 'package:equatable/equatable.dart';

class AuctionListItem extends Equatable {
  final String id;

  /// Jenis produk (`MM4` mobil, `MM2` motor).
  final String productId;
  final String name;
  final int price;
  final String location;

  /// Tanggal & jam lelang, sudah diformat (mis. "12 Des 2026", "10.00").
  final String date;
  final String time;
  final String? imageUrl;

  /// Waktu lelang ditayangkan (`created_at`); dasar urutan "Terbaru".
  final DateTime? createdAt;

  const AuctionListItem({
    this.id = '',
    this.productId = '',
    required this.name,
    required this.price,
    required this.location,
    required this.date,
    required this.time,
    this.imageUrl,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, productId, name, price, location, date, time, imageUrl, createdAt];
}
