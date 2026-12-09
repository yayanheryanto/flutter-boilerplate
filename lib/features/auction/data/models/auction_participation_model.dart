import 'package:emas/features/auction/domain/entities/auction_participation.dart';

/// `my_participation` di `GET /auctions` & `GET /auctions/{auction_id}`:
/// `{ "has_bid": true, "my_highest_bid": 107000000, "is_top_bidder": false }`.
class AuctionParticipationModel {
  const AuctionParticipationModel._();

  static AuctionParticipation fromJson(Object? json) {
    if (json is! Map) return AuctionParticipation.none;
    return AuctionParticipation(
      hasBid: json['has_bid'] == true,
      myHighestBid: (json['my_highest_bid'] as num?)?.toInt(),
      isTopBidder: json['is_top_bidder'] == true,
    );
  }
}
