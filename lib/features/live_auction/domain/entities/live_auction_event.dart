import 'package:equatable/equatable.dart';

// Entity domain untuk lelang live. Parsing JSON dari socket ada di
// `data/models/live_auction_event_mapper.dart` — domain tidak tahu format wire.
// Protokol lengkap: docs/api/live_auction.md.

// ─── Bidder type ──────────────────────────────────────────────────────────────

/// Jenis penawar untuk tampilan. `yourBid` ditentukan aplikasi dengan
/// membandingkan `bidder_id` dan `my_bidder_id` dari snapshot.
enum BidderType { floorBidder, onlineBidder, yourBid }

extension BidderTypeX on BidderType {
  String get label {
    switch (this) {
      case BidderType.floorBidder:
        return 'Floor Bidder';
      case BidderType.onlineBidder:
        return 'Online Bidder';
      case BidderType.yourBid:
        return 'Your Bid';
    }
  }
}

// ─── Bid entry ────────────────────────────────────────────────────────────────

class BidEntry extends Equatable {
  final String id;
  final int amount;
  final String bidderId;
  final BidderType type;
  final String bidderName;
  final DateTime timestamp;

  const BidEntry({
    required this.id,
    required this.amount,
    this.bidderId = '',
    required this.type,
    required this.bidderName,
    required this.timestamp,
  });

  /// Tandai sebagai milik user bila [myBidderId] cocok.
  BidEntry markOwn(String? myBidderId) => myBidderId != null && myBidderId.isNotEmpty && bidderId == myBidderId
      ? BidEntry(
          id: id,
          amount: amount,
          bidderId: bidderId,
          type: BidderType.yourBid,
          bidderName: bidderName,
          timestamp: timestamp,
        )
      : this;

  @override
  List<Object?> get props => [id, amount, bidderId, type, bidderName, timestamp];
}

// ─── Status ───────────────────────────────────────────────────────────────────

/// Status untuk UI (gabungan status room + koneksi).
enum LiveAuctionStatus { connecting, live, endingSoon, ended, disconnected, error }

/// Status room dari server.
enum LiveRoomStatus { live, endingSoon, ended }

/// Alasan server menolak penawaran.
enum BidRejectReason { bidTooLow, auctionEnded, notEligible, rateLimited, unknown }

// ─── Socket events (server → client) ─────────────────────────────────────────

abstract class LiveAuctionSocketEvent extends Equatable {
  /// Nomor urut event broadcast room (naik 1 per event). `null` untuk pesan
  /// khusus client ini (ack / error). Celah nomor → minta snapshot ulang.
  final int? seq;

  /// Jam server saat event dikirim; dipakai menyelaraskan hitung mundur.
  final DateTime? serverTime;

  const LiveAuctionSocketEvent({this.seq, this.serverTime});

  @override
  List<Object?> get props => [seq, serverTime];
}

/// State penuh room; dikirim saat (re)connect dan saat client minta `resync`.
class LiveAuctionSnapshotEvent extends LiveAuctionSocketEvent {
  final String auctionId;
  final String lotNumber;
  final String auctionName;
  final String year;
  final String location;
  final LiveRoomStatus status;
  final int basePrice;
  final int currentPrice;
  final int minIncrement;
  final int minNextBid;
  final int viewerCount;
  final DateTime? endsAt;

  /// `bidder_id` milik user yang login (dari token).
  final String myBidderId;

  /// Terbaru di depan.
  final List<BidEntry> bids;
  final BidEntry? winningBid;

  const LiveAuctionSnapshotEvent({
    super.seq,
    super.serverTime,
    required this.auctionId,
    required this.lotNumber,
    required this.auctionName,
    required this.year,
    required this.location,
    required this.status,
    required this.basePrice,
    required this.currentPrice,
    required this.minIncrement,
    required this.minNextBid,
    required this.viewerCount,
    required this.endsAt,
    required this.myBidderId,
    required this.bids,
    this.winningBid,
  });

  @override
  List<Object?> get props => [
        ...super.props, auctionId, lotNumber, auctionName, year, location, status, basePrice,
        currentPrice, minIncrement, minNextBid, viewerCount, endsAt, myBidderId, bids, winningBid,
      ];
}

/// Ada bid baru (dari siapa pun, termasuk milik sendiri).
class LiveAuctionNewBidEvent extends LiveAuctionSocketEvent {
  final BidEntry bid;
  final int currentPrice;
  final int minNextBid;

  const LiveAuctionNewBidEvent({super.seq, super.serverTime, required this.bid, required this.currentPrice, required this.minNextBid});

  @override
  List<Object?> get props => [...super.props, bid, currentPrice, minNextBid];
}

/// Penawaran user ([requestId]) diterima server.
class LiveAuctionBidAcceptedEvent extends LiveAuctionSocketEvent {
  final String requestId;
  final String bidId;

  const LiveAuctionBidAcceptedEvent({super.serverTime, required this.requestId, required this.bidId});

  @override
  List<Object?> get props => [...super.props, requestId, bidId];
}

/// Penawaran user ([requestId]) ditolak server.
class LiveAuctionBidRejectedEvent extends LiveAuctionSocketEvent {
  final String requestId;
  final BidRejectReason reason;
  final String message;
  final int? minNextBid;

  const LiveAuctionBidRejectedEvent({
    super.serverTime,
    required this.requestId,
    required this.reason,
    required this.message,
    this.minNextBid,
  });

  @override
  List<Object?> get props => [...super.props, requestId, reason, message, minNextBid];
}

class LiveAuctionViewerCountEvent extends LiveAuctionSocketEvent {
  final int count;

  const LiveAuctionViewerCountEvent({super.seq, super.serverTime, required this.count});

  @override
  List<Object?> get props => [...super.props, count];
}

/// Lelang segera berakhir pada [endsAt] (jam server).
class LiveAuctionEndingSoonEvent extends LiveAuctionSocketEvent {
  final DateTime endsAt;

  const LiveAuctionEndingSoonEvent({super.seq, super.serverTime, required this.endsAt});

  @override
  List<Object?> get props => [...super.props, endsAt];
}

/// Lelang berakhir; [winningBid] `null` bila tidak ada penawaran.
class LiveAuctionEndedEvent extends LiveAuctionSocketEvent {
  final BidEntry? winningBid;

  const LiveAuctionEndedEvent({super.seq, super.serverTime, this.winningBid});

  @override
  List<Object?> get props => [...super.props, winningBid];
}

/// Error dari server (mis. `unauthorized`, `channel_not_found`).
class LiveAuctionErrorEvent extends LiveAuctionSocketEvent {
  final String code;
  final String message;

  const LiveAuctionErrorEvent({required this.code, required this.message});

  @override
  List<Object?> get props => [...super.props, code, message];
}

/// Tipe pesan tidak dikenal / format rusak — diabaikan bloc.
class LiveAuctionUnknownEvent extends LiveAuctionSocketEvent {
  const LiveAuctionUnknownEvent();
}
