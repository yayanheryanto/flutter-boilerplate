import 'package:equatable/equatable.dart';

import 'package:emas/features/auction/domain/entities/auction_status.dart';

export 'package:emas/features/auction/domain/entities/auction_status.dart';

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

/// Kelengkapan dokumen (BPKB Fisik, STNK Fisik, Faktur, …).
class AuctionDocument extends Equatable {
  final String name;
  final bool available;

  const AuctionDocument({required this.name, required this.available});

  @override
  List<Object?> get props => [name, available];
}

/// Keikutsertaan pengguna di satu lelang: NPL sudah diverifikasi untuk lelang
/// ini (`POST /auctions/{auction_id}/npl/verify`).
class AuctionParticipation extends Equatable {
  final String nplNumber;
  final DateTime? joinedAt;

  const AuctionParticipation({required this.nplNumber, this.joinedAt});

  @override
  List<Object?> get props => [nplNumber, joinedAt];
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

  /// Kondisi unit dalam persen (mis. 85); `null` bila tidak dikirim.
  final int? conditionPercent;
  final List<String> imageUrls;
  final List<AuctionGrade> grades;

  /// Jadwal lelang (mulai–selesai); `null` bila tidak dikirim.
  final DateTime? auctionStart;
  final DateTime? auctionEnd;

  /// `live` → tombol Ikut Lelang aktif; `upcoming` / `ended` → nonaktif.
  final AuctionStatus status;
  final String location;

  /// Cabang Mega Finance (mis. `MKS` - Makasar).
  final String branchCode;
  final String branchName;
  final String unitBlock;
  final String picName;
  final String picPhone;
  final int adminFee;
  final List<AuctionSpec> specs;
  final List<AuctionDocument> documents;
  final String description;

  /// Keterangan tambahan, satu poin per item.
  final List<String> notes;

  /// Terisi bila pengguna sudah ikut lelang ini (`my_participation`);
  /// `null` = belum.
  final AuctionParticipation? myParticipation;

  const AuctionDetail({
    required this.id,
    required this.productId,
    required this.name,
    required this.year,
    required this.basePrice,
    required this.ppnPercent,
    required this.conditionPercent,
    required this.imageUrls,
    required this.grades,
    required this.auctionStart,
    required this.auctionEnd,
    required this.status,
    required this.location,
    required this.branchCode,
    required this.branchName,
    required this.unitBlock,
    required this.picName,
    required this.picPhone,
    required this.adminFee,
    required this.specs,
    required this.documents,
    required this.description,
    required this.notes,
    this.myParticipation,
  });

  bool get hasJoined => myParticipation != null;

  @override
  List<Object?> get props => [
        id, productId, name, year, basePrice, ppnPercent, conditionPercent, imageUrls, grades,
        auctionStart, auctionEnd, status, location, branchCode, branchName, unitBlock, picName, picPhone,
        adminFee, specs, documents, description, notes, myParticipation,
      ];
}
