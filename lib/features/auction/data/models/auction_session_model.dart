import 'package:emas/features/auction/domain/entities/auction_session.dart';

/// Item `GET /auction-sessions`:
/// ```json
/// {
///   "session_id": "SES-MM4-001",
///   "auction_id": "AUC-MM4-001",
///   "product_id": "MM4",
///   "product_name": "Mobil",
///   "branch": { "code": "FTW", "name": "Mega Finance Fatmawati" },
///   "start_at": "2026-12-07T15:00:00+07:00",
///   "end_at": "2026-12-07T18:00:00+07:00",
///   "status": "live",
///   "image_url": "https://…"
/// }
/// ```
class AuctionSessionModel {
  final AuctionSession entity;

  const AuctionSessionModel(this.entity);

  factory AuctionSessionModel.fromJson(Map<String, dynamic> json) {
    String str(Object? v) => v?.toString().trim() ?? '';
    DateTime date(String key) => (DateTime.tryParse(str(json[key])) ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal();
    final branch = json['branch'] is Map ? Map<String, dynamic>.from(json['branch'] as Map) : const <String, dynamic>{};

    return AuctionSessionModel(
      AuctionSession(
        id: str(json['session_id']),
        auctionId: str(json['auction_id']),
        productId: str(json['product_id']),
        productName: str(json['product_name']),
        branchCode: str(branch['code']),
        branchName: str(branch['name']),
        startAt: date('start_at'),
        endAt: date('end_at'),
        status: str(json['status']) == 'live' ? AuctionSessionStatus.live : AuctionSessionStatus.upcoming,
        imageUrl: str(json['image_url']).isEmpty ? null : str(json['image_url']),
      ),
    );
  }

  AuctionSession toEntity() => entity;
}
