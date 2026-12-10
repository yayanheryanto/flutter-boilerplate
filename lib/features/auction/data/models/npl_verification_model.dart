import 'package:emas/features/auction/domain/entities/npl_verification.dart';

/// `response` dari `POST /auctions/{auction_id}/npl/verify`:
/// `{ "auction_id": "AUC-MM4-001", "npl_number": "12345678", "deposit": 5000000 }`.
class NplVerificationModel {
  final Map<String, dynamic> json;

  const NplVerificationModel(this.json);

  factory NplVerificationModel.fromJson(Map<String, dynamic> json) => NplVerificationModel(json);

  NplVerification toEntity() => NplVerification(
        auctionId: json['auction_id']?.toString() ?? '',
        nplNumber: json['npl_number']?.toString() ?? '',
        deposit: (json['deposit'] as num?)?.toInt() ?? 0,
      );
}
