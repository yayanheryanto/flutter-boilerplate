import 'package:intl/intl.dart';

import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/auction/data/models/auction_participation_model.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';

/// Item `response` dari `GET /auctions`.
///
/// ```json
/// {
///   "auction_id": "AUC-MM4-001",
///   "product_id": "MM4",
///   "name": "DAIHATSU GRAND MAX BV - 1.3",
///   "price": 125000000,
///   "location": "Fatmawati",
///   "branch": { "code": "JKS", "name": "Jakarta Selatan" },
///   "start_at": "2026-12-12T10:00:00+07:00",
///   "end_at": "2026-12-12T13:00:00+07:00",
///   "status": "upcoming",
///   "image_url": "https://…",
///   "created_at": "2026-12-01T09:15:00+07:00"
/// }
/// ```
class AuctionListItemModel {
  final Map<String, dynamic> json;

  const AuctionListItemModel(this.json);

  factory AuctionListItemModel.fromJson(Map<String, dynamic> json) => AuctionListItemModel(json);

  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _time = DateFormat('HH.mm', 'id_ID');

  AuctionListItem toEntity() {
    DateTime? date(String key) => DateTime.tryParse(json[key]?.toString() ?? '')?.toLocal();
    final start = date('start_at');
    final image = json['image_url']?.toString().trim() ?? '';
    final branch = json['branch'] is Map ? json['branch'] as Map : const <String, dynamic>{};
    return AuctionListItem(
      id: json['auction_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      location: json['location']?.toString() ?? '',
      branchName: branch['name']?.toString() ?? '',
      date: start == null ? '' : _date.format(start),
      time: start == null ? '' : _time.format(start),
      startAt: start,
      endAt: date('end_at'),
      status: AuctionStatus.parse(json['status']),
      imageUrl: image.isEmpty ? null : image,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      participation: AuctionParticipationModel.fromJson(json['my_participation']),
    );
  }
}

/// `response` dari `GET /auctions?page=&per_page=`:
/// `{ "items": [...], "pagination": { "page": 1, "per_page": 50, "total": 11, "has_more": false } }`.
class AuctionListModel {
  final List<AuctionListItemModel> items;
  final PaginationModel pagination;

  const AuctionListModel({required this.items, required this.pagination});

  factory AuctionListModel.fromJson(Map<String, dynamic> json) {
    final raw = (json['items'] as List<dynamic>?) ?? const [];
    final items = raw.map((e) => AuctionListItemModel.fromJson(e as Map<String, dynamic>)).toList();
    return AuctionListModel(
      items: items,
      pagination: PaginationModel.fromJson(json['pagination'], itemCount: items.length),
    );
  }

  AuctionPage toEntity() => AuctionPage(
        items: items.map((m) => m.toEntity()).toList(growable: false),
        page: pagination.page,
        total: pagination.total,
        hasMore: pagination.hasMore,
      );
}
