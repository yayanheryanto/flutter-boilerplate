part of 'auction_list_bloc.dart';

abstract class AuctionListEvent extends Equatable {
  const AuctionListEvent();
  @override
  List<Object?> get props => [];
}

class AuctionListStarted extends AuctionListEvent {
  /// `MM4` mobil, `MM2` motor; `all` / `null` semua.
  final String? productId;

  /// `live` / `upcoming`; `null` = keduanya.
  final String? status;
  const AuctionListStarted({this.productId, this.status});
  @override
  List<Object?> get props => [productId, status];
}

/// Pull-to-refresh: muat ulang halaman 1 dengan pencarian/urutan/filter aktif.
class AuctionListRefreshed extends AuctionListEvent {
  const AuctionListRefreshed();
}

/// Scroll mendekati bawah → halaman berikutnya.
class AuctionListNextPageRequested extends AuctionListEvent {
  const AuctionListNextPageRequested();
}

class AuctionListSearchChanged extends AuctionListEvent {
  final String query;
  const AuctionListSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class AuctionListSortChanged extends AuctionListEvent {
  /// `null` = Reset (kembali ke urutan default server).
  final AuctionListSort? sort;
  const AuctionListSortChanged(this.sort);
  @override
  List<Object?> get props => [sort];
}

class AuctionListFilterChanged extends AuctionListEvent {
  final int? minimumPrice;
  final int? maximumPrice;
  const AuctionListFilterChanged({this.minimumPrice, this.maximumPrice});
  @override
  List<Object?> get props => [minimumPrice, maximumPrice];
}
