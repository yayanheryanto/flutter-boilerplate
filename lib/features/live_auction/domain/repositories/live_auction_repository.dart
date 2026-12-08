import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';

/// Kontrak domain untuk sesi lelang live (real-time).
abstract class LiveAuctionRepository {
  /// Event dari server untuk room yang sedang terhubung.
  Stream<LiveAuctionSocketEvent> get events;

  /// Perubahan status koneksi ke room.
  Stream<SocketConnectionStatus> get connectionStatus;

  /// Bergabung ke room lelang [auctionId].
  Future<void> connect(String auctionId);

  /// Mengirim penawaran; hasilnya datang sebagai `bid_accepted` / `bid_rejected`
  /// dengan [requestId] yang sama. `false` bila sedang tidak terhubung.
  bool placeBid({required String requestId, required int amount});

  /// Minta snapshot ulang. `false` bila sedang tidak terhubung.
  bool requestSnapshot();

  /// Keluar dari room.
  Future<void> disconnect();
}
