import 'package:equatable/equatable.dart';

/// Keikutsertaan user yang login di satu lelang (`my_participation`), dihitung
/// server dari tawaran user saat request — bukan data yang disimpan terpisah.
class AuctionParticipation extends Equatable {
  /// User pernah menawar di lelang ini.
  final bool hasBid;

  /// Tawaran tertinggi user; `null` bila belum menawar.
  final int? myHighestBid;

  /// Tawaran tertinggi lelang saat ini milik user.
  final bool isTopBidder;

  const AuctionParticipation({this.hasBid = false, this.myHighestBid, this.isTopBidder = false});

  static const none = AuctionParticipation();

  /// Sudah menawar tapi disalip.
  bool get isOutbid => hasBid && !isTopBidder;

  @override
  List<Object?> get props => [hasBid, myHighestBid, isTopBidder];
}
