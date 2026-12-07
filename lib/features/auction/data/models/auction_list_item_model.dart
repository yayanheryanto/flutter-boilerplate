import 'package:intl/intl.dart';

import 'package:emas/features/auction/domain/entities/auction_list_item.dart';

/// Item `response` dari `GET /auctions`.
///
/// ```json
/// {
///   "auction_id": "AUC-MM4-001",
///   "product_id": "MM4",
///   "name": "DAIHATSU GRAND MAX BV - 1.3",
///   "price": 125000000,
///   "location": "Fatmawati",
///   "auction_date": "2026-12-12T10:00:00+07:00",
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
    final at = DateTime.tryParse(json['auction_date']?.toString() ?? '')?.toLocal();
    final image = json['image_url']?.toString().trim() ?? '';
    return AuctionListItem(
      id: json['auction_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      location: json['location']?.toString() ?? '',
      date: at == null ? '' : _date.format(at),
      time: at == null ? '' : _time.format(at),
      imageUrl: image.isEmpty ? null : image,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }
}
