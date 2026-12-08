import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';

/// Mengubah pesan socket (JSON snake_case) menjadi entity domain.
/// Format rusak tidak melempar error: menjadi [LiveAuctionUnknownEvent].
class LiveAuctionEventMapper {
  const LiveAuctionEventMapper._();

  static LiveAuctionSocketEvent fromJson(Map<String, dynamic> json) {
    try {
      return _parse(json);
    } on Object {
      return const LiveAuctionUnknownEvent();
    }
  }

  static LiveAuctionSocketEvent _parse(Map<String, dynamic> json) {
    final seq = (json['seq'] as num?)?.toInt();
    final serverTime = _date(json['server_time']);
    switch (json['type'] as String?) {
      case 'snapshot':
        final auction = _map(json['auction']);
        final winning = json['winning_bid'];
        return LiveAuctionSnapshotEvent(
          seq: seq,
          serverTime: serverTime,
          auctionId: _str(auction['auction_id']),
          lotNumber: _str(auction['lot_number']),
          auctionName: _str(auction['name']),
          year: _str(auction['year']),
          location: _str(auction['location']),
          status: _roomStatus(json['status']),
          basePrice: _int(json['base_price']),
          currentPrice: _int(json['current_price']),
          minIncrement: _int(json['min_increment']),
          minNextBid: _int(json['min_next_bid']),
          viewerCount: _int(json['viewer_count']),
          endsAt: _date(json['ends_at']),
          myBidderId: _str(json['my_bidder_id']),
          bids: ((json['bids'] as List?) ?? const []).map((e) => bidFromJson(_map(e))).toList(),
          winningBid: winning is Map ? bidFromJson(_map(winning)) : null,
        );
      case 'new_bid':
        return LiveAuctionNewBidEvent(
          seq: seq,
          serverTime: serverTime,
          bid: bidFromJson(_map(json['bid'])),
          currentPrice: _int(json['current_price']),
          minNextBid: _int(json['min_next_bid']),
        );
      case 'bid_accepted':
        return LiveAuctionBidAcceptedEvent(
          serverTime: serverTime,
          requestId: _str(json['request_id']),
          bidId: _str(json['bid_id']),
        );
      case 'bid_rejected':
        return LiveAuctionBidRejectedEvent(
          serverTime: serverTime,
          requestId: _str(json['request_id']),
          reason: switch (json['reason']) {
            'bid_too_low' => BidRejectReason.bidTooLow,
            'auction_ended' => BidRejectReason.auctionEnded,
            'not_eligible' => BidRejectReason.notEligible,
            'rate_limited' => BidRejectReason.rateLimited,
            _ => BidRejectReason.unknown,
          },
          message: _str(json['message']),
          minNextBid: (json['min_next_bid'] as num?)?.toInt(),
        );
      case 'viewer_count':
        return LiveAuctionViewerCountEvent(seq: seq, serverTime: serverTime, count: _int(json['count']));
      case 'ending_soon':
        final endsAt = _date(json['ends_at']);
        if (endsAt == null) return const LiveAuctionUnknownEvent();
        return LiveAuctionEndingSoonEvent(seq: seq, serverTime: serverTime, endsAt: endsAt);
      case 'auction_ended':
        final winning = json['winning_bid'];
        return LiveAuctionEndedEvent(
          seq: seq,
          serverTime: serverTime,
          winningBid: winning is Map ? bidFromJson(_map(winning)) : null,
        );
      case 'error':
        return LiveAuctionErrorEvent(code: _str(json['code']), message: _str(json['message']));
      default:
        return const LiveAuctionUnknownEvent();
    }
  }

  static BidEntry bidFromJson(Map<String, dynamic> json) {
    return BidEntry(
      id: _str(json['bid_id']),
      amount: _int(json['amount']),
      bidderId: _str(json['bidder_id']),
      type: json['bidder_type'] == 'floor' ? BidderType.floorBidder : BidderType.onlineBidder,
      bidderName: json['bidder_name'] as String? ?? '-',
      timestamp: _date(json['created_at']) ?? DateTime.now(),
    );
  }

  static LiveRoomStatus _roomStatus(Object? value) => switch (value) {
        'ending_soon' => LiveRoomStatus.endingSoon,
        'ended' => LiveRoomStatus.ended,
        _ => LiveRoomStatus.live,
      };

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};
  static String _str(Object? value) => value?.toString() ?? '';
  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;
  static DateTime? _date(Object? value) => value == null ? null : DateTime.tryParse(value.toString())?.toLocal();
}
