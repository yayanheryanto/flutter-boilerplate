part of 'live_auction_bloc.dart';

class LiveAuctionState extends Equatable {
  final String auctionId;
  final String lotNumber;
  final String auctionName;
  final String year;
  final String location;
  final LiveAuctionStatus status;
  final SocketConnectionStatus connectionStatus;
  final int basePrice;
  final int currentPrice;
  final int minIncrement;

  /// Penawaran minimum berikutnya dari server (dipakai tombol "Tawar").
  final int minNextBid;

  /// Terbaru di depan; bid milik user bertipe `yourBid`.
  final List<BidEntry> bids;
  final int viewerCount;

  /// Waktu berakhir (jam server) dan selisih jam server − jam HP, untuk
  /// hitung mundur yang tidak terpengaruh jam HP yang salah.
  final DateTime? endsAt;
  final Duration serverClockOffset;
  final BidEntry? winningBid;
  final String myBidderId;

  /// `seq` event broadcast terakhir yang diterapkan.
  final int? lastSeq;

  /// Penawaran yang menunggu `bid_accepted` / `bid_rejected`.
  final String? pendingBidRequestId;

  /// Pesan sekali tampil (penolakan / timeout). [noticeId] naik tiap pesan
  /// baru agar listener tahu ada pesan meski teksnya sama.
  final String? notice;
  final int noticeId;
  final String? errorMessage;

  /// Detail unit (foto, spesifikasi, grade); `null` bila belum / gagal dimuat.
  final AuctionDetail? detail;
  final bool detailLoading;

  const LiveAuctionState({
    required this.auctionId,
    this.lotNumber = '',
    this.auctionName = '',
    this.year = '',
    this.location = '',
    this.status = LiveAuctionStatus.connecting,
    this.connectionStatus = SocketConnectionStatus.disconnected,
    this.basePrice = 0,
    this.currentPrice = 0,
    this.minIncrement = 0,
    this.minNextBid = 0,
    this.bids = const [],
    this.viewerCount = 0,
    this.endsAt,
    this.serverClockOffset = Duration.zero,
    this.winningBid,
    this.myBidderId = '',
    this.lastSeq,
    this.pendingBidRequestId,
    this.notice,
    this.noticeId = 0,
    this.errorMessage,
    this.detail,
    this.detailLoading = true,
  });

  const LiveAuctionState.initial({required String auctionId}) : this(auctionId: auctionId);

  bool get isPlacingBid => pendingBidRequestId != null;

  /// Nominal tombol "Tawar".
  int get nextBidAmount => minNextBid > 0 ? minNextBid : currentPrice + minIncrement;

  bool get isLive => status == LiveAuctionStatus.live || status == LiveAuctionStatus.endingSoon;

  /// Bisa menawar: room berlangsung, koneksi tersambung, tidak menunggu ack.
  bool get canBid => isLive && connectionStatus == SocketConnectionStatus.connected && !isPlacingBid;

  /// Sisa waktu menurut jam server.
  Duration? remainingAt(DateTime deviceNow) {
    final end = endsAt;
    if (end == null) return null;
    final left = end.difference(deviceNow.add(serverClockOffset));
    return left.isNegative ? Duration.zero : left;
  }

  LiveAuctionState copyWith({
    String? lotNumber,
    String? auctionName,
    String? year,
    String? location,
    LiveAuctionStatus? status,
    SocketConnectionStatus? connectionStatus,
    int? basePrice,
    int? currentPrice,
    int? minIncrement,
    int? minNextBid,
    List<BidEntry>? bids,
    int? viewerCount,
    Object? endsAt = _unset,
    Duration? serverClockOffset,
    Object? winningBid = _unset,
    String? myBidderId,
    Object? lastSeq = _unset,
    Object? pendingBidRequestId = _unset,
    String? notice,
    int? noticeId,
    Object? errorMessage = _unset,
    AuctionDetail? detail,
    bool? detailLoading,
  }) {
    return LiveAuctionState(
      auctionId: auctionId,
      lotNumber: lotNumber ?? this.lotNumber,
      auctionName: auctionName ?? this.auctionName,
      year: year ?? this.year,
      location: location ?? this.location,
      status: status ?? this.status,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      basePrice: basePrice ?? this.basePrice,
      currentPrice: currentPrice ?? this.currentPrice,
      minIncrement: minIncrement ?? this.minIncrement,
      minNextBid: minNextBid ?? this.minNextBid,
      bids: bids ?? this.bids,
      viewerCount: viewerCount ?? this.viewerCount,
      endsAt: identical(endsAt, _unset) ? this.endsAt : endsAt as DateTime?,
      serverClockOffset: serverClockOffset ?? this.serverClockOffset,
      winningBid: identical(winningBid, _unset) ? this.winningBid : winningBid as BidEntry?,
      myBidderId: myBidderId ?? this.myBidderId,
      lastSeq: identical(lastSeq, _unset) ? this.lastSeq : lastSeq as int?,
      pendingBidRequestId:
          identical(pendingBidRequestId, _unset) ? this.pendingBidRequestId : pendingBidRequestId as String?,
      notice: notice ?? this.notice,
      noticeId: noticeId ?? this.noticeId,
      errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      detail: detail ?? this.detail,
      detailLoading: detailLoading ?? this.detailLoading,
    );
  }

  static const _unset = Object();

  @override
  List<Object?> get props => [
        auctionId, lotNumber, auctionName, year, location, status, connectionStatus, basePrice,
        currentPrice, minIncrement, minNextBid, bids, viewerCount, endsAt, serverClockOffset,
        winningBid, myBidderId, lastSeq, pendingBidRequestId, notice, noticeId, errorMessage,
        detail, detailLoading,
      ];
}
