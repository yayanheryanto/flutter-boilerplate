import 'package:equatable/equatable.dart';

import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';

/// Urutan daftar lelang (query `sort`); `null` = default server (jadwal terdekat).
enum AuctionListSort {
  newest('newest'),
  lowestPrice('lowest_price'),
  highestPrice('highest_price');

  const AuctionListSort(this.apiValue);
  final String apiValue;
}

/// Parameter `GET /auctions`.
class AuctionListParams extends Equatable {
  /// `MM4` mobil, `MM2` motor, `all` / `null` semua.
  final String? productId;
  final int page;
  final int perPage;

  /// Pencarian nama / lokasi (`q`).
  final String? query;
  final AuctionListSort? sort;
  final int? minPrice;
  final int? maxPrice;

  /// Hanya `live` / `upcoming`; `null` = keduanya.
  final AuctionStatus? status;

  const AuctionListParams({
    this.productId,
    this.page = 1,
    this.perPage = 10,
    this.query,
    this.sort,
    this.minPrice,
    this.maxPrice,
    this.status,
  });

  @override
  List<Object?> get props => [productId, page, perPage, query, sort, minPrice, maxPrice, status];
}

/// Satu halaman hasil `GET /auctions`.
class AuctionPage extends Equatable {
  final List<AuctionListItem> items;
  final int page;
  final int total;
  final bool hasMore;

  const AuctionPage({required this.items, required this.page, required this.total, required this.hasMore});

  @override
  List<Object?> get props => [items, page, total, hasMore];
}
