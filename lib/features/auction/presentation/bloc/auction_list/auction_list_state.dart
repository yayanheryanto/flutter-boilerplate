part of 'auction_list_bloc.dart';

enum AuctionListStatus { initial, loading, loaded, failure }
enum AuctionListSort { newest, lowestPrice, highestPrice }

class AuctionListState extends Equatable {
  final AuctionListStatus status;
  final List<AuctionListItem> items;

  /// Jumlah lelang dari API sebelum pencarian/filter; 0 → "Belum ada lelang saat ini".
  final int totalCount;
  final String query;
  /// `null` = belum memilih urutan (urutan asli dari API).
  final AuctionListSort? sort;
  final int? minimumPrice;
  final int? maximumPrice;
  final String? errorMessage;

  const AuctionListState({
    this.status = AuctionListStatus.initial,
    this.items = const [],
    this.totalCount = 0,
    this.query = '',
    this.sort,
    this.minimumPrice,
    this.maximumPrice,
    this.errorMessage,
  });

  AuctionListState copyWith({
    AuctionListStatus? status,
    List<AuctionListItem>? items,
    int? totalCount,
    String? query,
    Object? sort = _unset,
    Object? minimumPrice = _unset,
    Object? maximumPrice = _unset,
    Object? errorMessage = _unset,
  }) {
    return AuctionListState(
      status: status ?? this.status,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      query: query ?? this.query,
      sort: identical(sort, _unset) ? this.sort : sort as AuctionListSort?,
      minimumPrice: identical(minimumPrice, _unset) ? this.minimumPrice : minimumPrice as int?,
      maximumPrice: identical(maximumPrice, _unset) ? this.maximumPrice : maximumPrice as int?,
      errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
    );
  }

  static const _unset = Object();

  @override
  List<Object?> get props => [status, items, totalCount, query, sort, minimumPrice, maximumPrice, errorMessage];
}
