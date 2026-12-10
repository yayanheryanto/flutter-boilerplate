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
///   "condition_percent": 80,
///   "image_urls": ["https://…", "https://…"],
///   "grades": [{ "name": "Interior", "grade": "A" }],
///   "start_at": "2026-12-12T10:00:00+07:00",
///   "end_at": "2026-12-12T13:00:00+07:00",
///   "status": "upcoming",
///   "location": "Fatmawati",
///   "branch": { "code": "JKS", "name": "Jakarta Selatan" },
///   "unit_block": "A",
///   "pic": { "name": "Dinda", "phone": "0817637826372" },
///   "admin_fee": 2500000,
///   "specs": [{ "label": "Merk", "value": "Daihatsu" }],
///   "documents": [{ "name": "BPKB Fisik", "available": true }],
///   "description": "Unit operasional, mesin halus.",
///   "notes": ["Terdapat pengenaan biaya admin sebesar 1% dari harga yang disepakati."],
///   "my_participation": { "npl_number": "12345678", "joined_at": "…" }   // null = belum ikut
/// }
/// ```
class AuctionDetailModel {
  final Map<String, dynamic> json;

  const AuctionDetailModel(this.json);

  factory AuctionDetailModel.fromJson(Map<String, dynamic> json) => AuctionDetailModel(json);

  AuctionDetail toEntity() {
    String str(Map<String, dynamic> m, String key) => m[key]?.toString().trim() ?? '';
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    Map<String, dynamic> obj(String key) =>
        json[key] is Map ? Map<String, dynamic>.from(json[key] as Map) : const <String, dynamic>{};
    List<Map<String, dynamic>> list(String key) =>
        (json[key] as List?)?.whereType<Map<dynamic, dynamic>>().map(Map<String, dynamic>.from).toList() ?? const [];
    List<String> strings(String key) =>
        (json[key] as List?)?.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList() ?? const [];
    DateTime? date(String key) => DateTime.tryParse(str(json, key))?.toLocal();

    final pic = obj('pic');
    final branch = obj('branch');

    return AuctionDetail(
      id: str(json, 'auction_id'),
      productId: str(json, 'product_id'),
      name: str(json, 'name'),
      year: str(json, 'year'),
      basePrice: number('base_price'),
      ppnPercent: number('ppn_percent'),
      conditionPercent: (json['condition_percent'] as num?)?.toInt(),
      imageUrls: strings('image_urls'),
      grades: [for (final g in list('grades')) AuctionGrade(name: str(g, 'name'), grade: str(g, 'grade'))],
      auctionStart: date('start_at'),
      auctionEnd: date('end_at'),
      status: AuctionStatus.parse(json['status']),
      location: str(json, 'location'),
      branchCode: str(branch, 'code'),
      branchName: str(branch, 'name'),
      unitBlock: str(json, 'unit_block'),
      picName: str(pic, 'name'),
      picPhone: str(pic, 'phone'),
      adminFee: number('admin_fee'),
      specs: [for (final s in list('specs')) AuctionSpec(label: str(s, 'label'), value: str(s, 'value'))],
      documents: [
        for (final d in list('documents')) AuctionDocument(name: str(d, 'name'), available: d['available'] == true),
      ],
      description: str(json, 'description'),
      myParticipation: json['my_participation'] is Map
          ? AuctionParticipation(
              nplNumber: str(obj('my_participation'), 'npl_number'),
              joinedAt: DateTime.tryParse(str(obj('my_participation'), 'joined_at'))?.toLocal(),
            )
          : null,
      notes: strings('notes'),
    );
  }
}
