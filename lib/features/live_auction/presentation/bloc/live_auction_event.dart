part of 'live_auction_bloc.dart';

abstract class LiveAuctionEvent extends Equatable {
  const LiveAuctionEvent();

  @override
  List<Object?> get props => [];
}

/// Masuk ke room lelang [auctionId]. Dispatch sekali saat halaman dibuka.
class LiveAuctionStarted extends LiveAuctionEvent {
  final String auctionId;

  const LiveAuctionStarted({required this.auctionId});

  @override
  List<Object?> get props => [auctionId];
}

/// User menekan tombol tawar.
class LiveAuctionBidPlaced extends LiveAuctionEvent {
  final int amount;

  const LiveAuctionBidPlaced({required this.amount});

  @override
  List<Object?> get props => [amount];
}

/// Aplikasi ke background → putus koneksi (hemat baterai & kuota).
class LiveAuctionPaused extends LiveAuctionEvent {
  const LiveAuctionPaused();
}

/// Aplikasi kembali ke foreground → sambung lagi (server kirim snapshot).
class LiveAuctionResumed extends LiveAuctionEvent {
  const LiveAuctionResumed();
}

/// Internal — pesan baru dari socket.
class LiveAuctionSocketEventReceived extends LiveAuctionEvent {
  final LiveAuctionSocketEvent event;

  const LiveAuctionSocketEventReceived(this.event);

  @override
  List<Object?> get props => [event];
}

/// Internal — status koneksi socket berubah.
class LiveAuctionConnectionStatusChanged extends LiveAuctionEvent {
  final SocketConnectionStatus status;

  const LiveAuctionConnectionStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}

/// Internal — penawaran [requestId] tidak dibalas server dalam batas waktu.
class LiveAuctionBidTimedOut extends LiveAuctionEvent {
  final String requestId;

  const LiveAuctionBidTimedOut(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

/// Internal — detail unit selesai dimuat (`null` bila gagal).
class LiveAuctionDetailLoaded extends LiveAuctionEvent {
  final AuctionDetail? detail;

  const LiveAuctionDetailLoaded(this.detail);

  @override
  List<Object?> get props => [detail];
}

/// Internal — sisa waktu lelang mencapai ambang `endingSoon`.
class LiveAuctionEndingSoonReached extends LiveAuctionEvent {
  const LiveAuctionEndingSoonReached();
}
