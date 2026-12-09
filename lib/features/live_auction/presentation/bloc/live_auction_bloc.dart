import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_detail_usecase.dart';
import 'package:emas/features/live_auction/domain/usecases/live_auction_usecases.dart';
import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';

part 'live_auction_event.dart';

part 'live_auction_state.dart';

/// Sesi lelang live (protokol: docs/api/live_auction.md).
///
/// - Snapshot (saat connect / reconnect / resync) mengganti seluruh state
/// - Event broadcast diterapkan berurutan menurut `seq`; duplikat diabaikan,
///   celah → minta snapshot ulang
/// - `endingSoon` dihitung dari `ends_at` (sisa ≤ [endingSoonThreshold])
/// - Penawaran menunggu `bid_accepted` / `bid_rejected` ([_bidTimeout])
/// - Bid milik user ditandai dengan `my_bidder_id` dari snapshot
@injectable
class LiveAuctionBloc extends Bloc<LiveAuctionEvent, LiveAuctionState> {
  final WatchLiveAuctionEventsUseCase _watchEvents;
  final WatchLiveAuctionConnectionUseCase _watchConnection;
  final JoinLiveAuctionUseCase _joinAuction;
  final PlaceLiveBidUseCase _placeBid;
  final ResyncLiveAuctionUseCase _resync;
  final LeaveLiveAuctionUseCase _leaveAuction;

  /// Foto, spesifikasi & grade unit dari `GET /auctions/{auction_id}`.
  final GetAuctionDetailUseCase _getAuctionDetail;

  static const _bidTimeout = Duration(seconds: 10);

  /// Sisa waktu (menurut jam server) saat status berubah ke `endingSoon`.
  static const endingSoonThreshold = Duration(seconds: 15);

  StreamSubscription<LiveAuctionSocketEvent>? _eventsSub;
  StreamSubscription<SocketConnectionStatus>? _statusSub;
  Timer? _bidTimer;
  Timer? _endingSoonTimer;
  int _requestCounter = 0;

  LiveAuctionBloc(
    this._watchEvents,
    this._watchConnection,
    this._joinAuction,
    this._placeBid,
    this._resync,
    this._leaveAuction,
    this._getAuctionDetail,
  ) : super(const LiveAuctionState.initial(auctionId: '')) {
    on<LiveAuctionStarted>(_onStarted);
    on<LiveAuctionBidPlaced>(_onBidPlaced);
    on<LiveAuctionBidTimedOut>(_onBidTimedOut);
    on<LiveAuctionPaused>(_onPaused);
    on<LiveAuctionResumed>(_onResumed);
    on<LiveAuctionSocketEventReceived>(_onSocketEventReceived);
    on<LiveAuctionConnectionStatusChanged>(_onConnectionStatusChanged);
    on<LiveAuctionDetailLoaded>(_onDetailLoaded);
    on<LiveAuctionEndingSoonReached>(_onEndingSoonReached);
  }

  Future<void> _onStarted(LiveAuctionStarted event, Emitter<LiveAuctionState> emit) async {
    emit(LiveAuctionState.initial(auctionId: event.auctionId));

    // Info unit (REST) dimuat paralel dengan masuk room (socket).
    unawaited(
      _getAuctionDetail(event.auctionId).then((result) {
        if (!isClosed) add(LiveAuctionDetailLoaded(result.toNullable()));
      }),
    );

    await _eventsSub?.cancel();
    await _statusSub?.cancel();
    _eventsSub = _watchEvents().listen(
      (e) => add(LiveAuctionSocketEventReceived(e)),
      // Error stream tidak boleh mematikan halaman; koneksi diurus socket service.
      onError: (Object _) {},
    );
    _statusSub = _watchConnection().listen(
      (s) => add(LiveAuctionConnectionStatusChanged(s)),
      onError: (Object _) {},
    );

    await _joinAuction(event.auctionId);
  }

  void _onEndingSoonReached(LiveAuctionEndingSoonReached event, Emitter<LiveAuctionState> emit) {
    if (state.status == LiveAuctionStatus.live) emit(state.copyWith(status: LiveAuctionStatus.endingSoon));
  }

  /// Jadwalkan perubahan ke `endingSoon` saat sisa waktu ≤ [endingSoonThreshold]
  /// (sisa dihitung dari `ends_at` dengan koreksi jam server).
  void _scheduleEndingSoon() {
    _endingSoonTimer?.cancel();
    final remaining = state.remainingAt(DateTime.now());
    if (remaining == null || state.status != LiveAuctionStatus.live) return;
    final untilEndingSoon = remaining - endingSoonThreshold;
    if (untilEndingSoon <= Duration.zero) {
      add(const LiveAuctionEndingSoonReached());
    } else {
      _endingSoonTimer = Timer(untilEndingSoon, () => add(const LiveAuctionEndingSoonReached()));
    }
  }

  void _onDetailLoaded(LiveAuctionDetailLoaded event, Emitter<LiveAuctionState> emit) =>
      emit(state.copyWith(detail: event.detail, detailLoading: false));

  Future<void> _onPaused(LiveAuctionPaused event, Emitter<LiveAuctionState> emit) async {
    if (state.status == LiveAuctionStatus.ended) return;
    _clearPendingBid(emit);
    await _leaveAuction();
  }

  Future<void> _onResumed(LiveAuctionResumed event, Emitter<LiveAuctionState> emit) async {
    if (state.status == LiveAuctionStatus.ended || state.auctionId.isEmpty) return;
    emit(state.copyWith(lastSeq: null));
    await _joinAuction(state.auctionId);
  }

  void _onBidPlaced(LiveAuctionBidPlaced event, Emitter<LiveAuctionState> emit) {
    if (!state.canBid) return;
    final requestId = '${DateTime.now().microsecondsSinceEpoch}-${++_requestCounter}';
    if (!_placeBid(requestId: requestId, amount: event.amount)) {
      _notify(emit, 'Koneksi terputus, penawaran tidak terkirim.');
      return;
    }
    emit(state.copyWith(pendingBidRequestId: requestId));
    _bidTimer?.cancel();
    _bidTimer = Timer(_bidTimeout, () => add(LiveAuctionBidTimedOut(requestId)));
  }

  void _onBidTimedOut(LiveAuctionBidTimedOut event, Emitter<LiveAuctionState> emit) {
    if (state.pendingBidRequestId != event.requestId) return;
    emit(state.copyWith(pendingBidRequestId: null));
    _notify(emit, 'Penawaran belum terkonfirmasi. Periksa riwayat penawaran sebelum menawar lagi.');
  }

  void _onConnectionStatusChanged(LiveAuctionConnectionStatusChanged event, Emitter<LiveAuctionState> emit) {
    final connected = event.status == SocketConnectionStatus.connected;
    if (!connected && state.isPlacingBid) _clearPendingBid(emit);
    emit(
      state.copyWith(
        connectionStatus: event.status,
        // Setelah putus, urutan event diulang dari snapshot berikutnya.
        lastSeq: connected ? state.lastSeq : null,
      ),
    );
  }

  void _onSocketEventReceived(LiveAuctionSocketEventReceived event, Emitter<LiveAuctionState> emit) {
    final e = event.event;
    final offset = e.serverTime?.difference(DateTime.now());

    switch (e) {
      case LiveAuctionSnapshotEvent():
        emit(
          state.copyWith(
            lotNumber: e.lotNumber,
            auctionName: e.auctionName,
            year: e.year,
            location: e.location,
            status: switch (e.status) {
              LiveRoomStatus.live => LiveAuctionStatus.live,
              LiveRoomStatus.ended => LiveAuctionStatus.ended,
            },
            basePrice: e.basePrice,
            currentPrice: e.currentPrice,
            minIncrement: e.minIncrement,
            minNextBid: e.minNextBid,
            viewerCount: e.viewerCount,
            endsAt: e.endsAt,
            serverClockOffset: offset,
            myBidderId: e.myBidderId,
            bids: [for (final bid in e.bids) bid.markOwn(e.myBidderId)],
            winningBid: e.winningBid?.markOwn(e.myBidderId),
            lastSeq: e.seq,
            errorMessage: null,
          ),
        );
        _scheduleEndingSoon();
        return;

      case LiveAuctionBidAcceptedEvent():
        if (e.requestId != state.pendingBidRequestId) return;
        _bidTimer?.cancel();
        emit(state.copyWith(pendingBidRequestId: null));
        return;

      case LiveAuctionBidRejectedEvent():
        if (e.requestId != state.pendingBidRequestId) return;
        _bidTimer?.cancel();
        emit(state.copyWith(pendingBidRequestId: null, minNextBid: e.minNextBid));
        _notify(emit, e.message.isNotEmpty ? e.message : _rejectMessage(e.reason));
        return;

      case LiveAuctionErrorEvent():
        _bidTimer?.cancel();
        emit(state.copyWith(status: LiveAuctionStatus.error, errorMessage: e.message, pendingBidRequestId: null));
        return;

      case LiveAuctionUnknownEvent():
        return;
    }

    // Event broadcast lainnya: cek urutan `seq`.
    if (!_acceptSequence(e, emit)) return;

    switch (e) {
      case LiveAuctionNewBidEvent():
        if (state.bids.any((b) => b.id == e.bid.id)) return;
        emit(
          state.copyWith(
            status: state.status == LiveAuctionStatus.connecting ? LiveAuctionStatus.live : null,
            currentPrice: e.currentPrice,
            minNextBid: e.minNextBid,
            bids: [e.bid.markOwn(state.myBidderId), ...state.bids],
          ),
        );
      case LiveAuctionViewerCountEvent():
        emit(state.copyWith(viewerCount: e.count));
      case LiveAuctionEndedEvent():
        _bidTimer?.cancel();
        _endingSoonTimer?.cancel();
        emit(
          state.copyWith(
            status: LiveAuctionStatus.ended,
            winningBid: e.winningBid?.markOwn(state.myBidderId),
            pendingBidRequestId: null,
          ),
        );
      default:
        break;
    }
  }

  /// `true` bila event boleh diterapkan. Duplikat/lama → abaikan;
  /// ada yang terlewat → minta snapshot ulang (event ini diabaikan).
  bool _acceptSequence(LiveAuctionSocketEvent e, Emitter<LiveAuctionState> emit) {
    final seq = e.seq;
    final last = state.lastSeq;
    if (seq == null || last == null) {
      if (seq != null) emit(state.copyWith(lastSeq: seq));
      return true;
    }
    if (seq <= last) return false;
    if (seq > last + 1) {
      _resync();
      return false;
    }
    emit(state.copyWith(lastSeq: seq));
    return true;
  }

  void _clearPendingBid(Emitter<LiveAuctionState> emit) {
    if (!state.isPlacingBid) return;
    _bidTimer?.cancel();
    emit(state.copyWith(pendingBidRequestId: null));
    _notify(emit, 'Koneksi terputus. Periksa riwayat penawaran sebelum menawar lagi.');
  }

  void _notify(Emitter<LiveAuctionState> emit, String message) =>
      emit(state.copyWith(notice: message, noticeId: state.noticeId + 1));

  static String _rejectMessage(BidRejectReason reason) => switch (reason) {
        BidRejectReason.bidTooLow => 'Penawaran sudah disalip, coba nominal berikutnya.',
        BidRejectReason.auctionEnded => 'Lelang sudah berakhir.',
        BidRejectReason.notEligible => 'Anda belum bisa menawar di lelang ini.',
        BidRejectReason.rateLimited => 'Terlalu cepat, coba beberapa saat lagi.',
        BidRejectReason.unknown => 'Penawaran ditolak.',
      };

  @override
  Future<void> close() async {
    _bidTimer?.cancel();
    _endingSoonTimer?.cancel();
    await _eventsSub?.cancel();
    await _statusSub?.cancel();
    await _leaveAuction();
    return super.close();
  }
}
