import 'package:equatable/equatable.dart';

/// Nilai grade satu bagian unit (mis. Interior: A).
class AuctionGrade extends Equatable {
  final String name;
  final String grade;

  const AuctionGrade({required this.name, required this.grade});

  @override
  List<Object?> get props => [name, grade];
}

/// Baris "label : nilai" di Detail Barang.
class AuctionSpec extends Equatable {
  final String label;
  final String value;

  const AuctionSpec({required this.label, required this.value});

  @override
  List<Object?> get props => [label, value];
}

/// Detail satu lelang (`GET /auctions/{auction_id}`).
class AuctionDetail extends Equatable {
  final String id;
  final String productId;
  final String name;
  final String year;
  final int basePrice;

  /// PPN dalam persen (mis. 10) untuk catatan "*Terdapat biaya PPN 10%".
  final int ppnPercent;
  final String? imageUrl;
  final List<AuctionGrade> grades;

  /// Jadwal lelang; `null` bila tidak dikirim.
  final DateTime? auctionAt;
  final String location;
  final String unitBlock;
  final String picName;
  final String picPhone;
  final int adminFee;
  final List<AuctionSpec> specs;

  const AuctionDetail({
    required this.id,
    required this.productId,
    required this.name,
    required this.year,
    required this.basePrice,
    required this.ppnPercent,
    required this.imageUrl,
    required this.grades,
    required this.auctionAt,
    required this.location,
    required this.unitBlock,
    required this.picName,
    required this.picPhone,
    required this.adminFee,
    required this.specs,
  });

  @override
  List<Object?> get props => [
        id, productId, name, year, basePrice, ppnPercent, imageUrl, grades,
        auctionAt, location, unitBlock, picName, picPhone, adminFee, specs,
      ];
}
