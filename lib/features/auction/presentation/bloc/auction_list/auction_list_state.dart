part of 'auction_list_bloc.dart';

enum AuctionListStatus { initial, loading, loaded, failure }

class AuctionListState extends Equatable {
  final AuctionListStatus status;
  final List<AuctionListItem> items;

  /// Halaman terakhir yang sudah dimuat.
  final int page;
  final bool hasMore;
  final bool isRefreshing;
  final bool isLoadingMore;

  /// Memuat halaman berikutnya gagal → "Coba lagi" di bawah daftar.
  final bool loadMoreFailed;
  final String query;

  /// `null` = belum memilih urutan (default server: jadwal terdekat).
  final AuctionListSort? sort;
  final int? minimumPrice;
  final int? maximumPrice;
  final String? errorMessage;

  const AuctionListState({
    this.status = AuctionListStatus.initial,
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.query = '',
    this.sort,
    this.minimumPrice,
    this.maximumPrice,
    this.errorMessage,
  });

  /// Ada pencarian / filter harga aktif: hasil kosong berarti "tidak cocok",
  /// bukan "belum ada lelang".
  bool get hasSearchOrFilter => query.trim().isNotEmpty || minimumPrice != null || maximumPrice != null;

  AuctionListState copyWith({
    AuctionListStatus? status,
    List<AuctionListItem>? items,
    int? page,
    bool? hasMore,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? loadMoreFailed,
    String? query,
    Object? sort = _unset,
    Object? minimumPrice = _unset,
    Object? maximumPrice = _unset,
    Object? errorMessage = _unset,
  }) {
    return AuctionListState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      query: query ?? this.query,
      sort: identical(sort, _unset) ? this.sort : sort as AuctionListSort?,
      minimumPrice: identical(minimumPrice, _unset) ? this.minimumPrice : minimumPrice as int?,
      maximumPrice: identical(maximumPrice, _unset) ? this.maximumPrice : maximumPrice as int?,
      errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
    );
  }

  static const _unset = Object();

  @override
  List<Object?> get props => [
        status, items, page, hasMore, isRefreshing, isLoadingMore, loadMoreFailed,
        query, sort, minimumPrice, maximumPrice, errorMessage,
      ];
}
