import 'package:injectable/injectable.dart';

import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';
import 'package:emas/features/live_auction/data/models/live_auction_event_mapper.dart';

abstract class LiveAuctionSocketDataSource {
  Stream<LiveAuctionSocketEvent> get events;

  Stream<SocketConnectionStatus> get connectionStatus;

  Future<void> connect(String auctionId);

  /// `false` bila sedang tidak terhubung.
  bool placeBid({required String requestId, required int amount});

  /// Minta snapshot ulang (mis. ada celah `seq`).
  bool requestSnapshot();

  Future<void> disconnect();
}

@Injectable(as: LiveAuctionSocketDataSource)
class LiveAuctionSocketDataSourceImpl implements LiveAuctionSocketDataSource {
  final AppSocketService _socket;

  LiveAuctionSocketDataSourceImpl(this._socket);

  /// Channel room lelang live.
  static String channelOf(String auctionId) => 'live-auction:$auctionId';

  @override
  Stream<LiveAuctionSocketEvent> get events => _socket.messages.map(LiveAuctionEventMapper.fromJson);

  @override
  Stream<SocketConnectionStatus> get connectionStatus => _socket.connectionStatus;

  @override
  Future<void> connect(String auctionId) => _socket.connect(channelOf(auctionId));

  @override
  bool placeBid({required String requestId, required int amount}) =>
      _socket.send({'type': 'place_bid', 'request_id': requestId, 'amount': amount});

  @override
  bool requestSnapshot() => _socket.send(const {'type': 'resync'});

  @override
  Future<void> disconnect() => _socket.disconnect();
}
