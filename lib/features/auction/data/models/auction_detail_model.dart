import 'package:emas/features/auction/domain/entities/auction_detail.dart';

/// `response` dari `GET /auctions/{auction_id}`.
///
/// ```json
/// {
///   "auction_id": "AUC-MM4-001",
///   "product_id": "MM4",
///   "name": "DAIHATSU GRAND MAX BV - 1.3",
///   "year": "2021",
///   "base_price": 106000000,
///   "ppn_percent": 10,
///   "image_url": "https://…",
///   "grades": [{ "name": "Interior", "grade": "A" }],
///   "auction_date": "2026-05-27T10:00:00+07:00",
///   "location": "Fatmawati",
///   "unit_block": "A",
///   "pic": { "name": "Dinda", "phone": "0817637826372" },
///   "admin_fee": 2500000,
///   "specs": [{ "label": "Transmisi", "value": "MT" }]
/// }
/// ```
class AuctionDetailModel {
  final Map<String, dynamic> json;

  const AuctionDetailModel(this.json);

  factory AuctionDetailModel.fromJson(Map<String, dynamic> json) => AuctionDetailModel(json);

  AuctionDetail toEntity() {
    String str(Map<String, dynamic> m, String key) => m[key]?.toString().trim() ?? '';
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    List<Map<String, dynamic>> list(String key) =>
        (json[key] as List?)?.whereType<Map>().map(Map<String, dynamic>.from).toList() ?? const [];

    final pic = json['pic'] is Map ? Map<String, dynamic>.from(json['pic'] as Map) : const <String, dynamic>{};
    final image = str(json, 'image_url');

    return AuctionDetail(
      id: str(json, 'auction_id'),
      productId: str(json, 'product_id'),
      name: str(json, 'name'),
      year: str(json, 'year'),
      basePrice: number('base_price'),
      ppnPercent: number('ppn_percent'),
      imageUrl: image.isEmpty ? null : image,
      grades: [for (final g in list('grades')) AuctionGrade(name: str(g, 'name'), grade: str(g, 'grade'))],
      auctionAt: DateTime.tryParse(str(json, 'auction_date'))?.toLocal(),
      location: str(json, 'location'),
      unitBlock: str(json, 'unit_block'),
      picName: str(pic, 'name'),
      picPhone: str(pic, 'phone'),
      adminFee: number('admin_fee'),
      specs: [for (final s in list('specs')) AuctionSpec(label: str(s, 'label'), value: str(s, 'value'))],
    );
  }
}
