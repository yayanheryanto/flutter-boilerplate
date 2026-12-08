import 'package:injectable/injectable.dart';

import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';
import 'package:emas/features/live_auction/domain/repositories/live_auction_repository.dart';

// Use case sesi lelang live. Sengaja tidak memakai `UseCase<Either<..>>`
// karena alirannya berbasis stream/real-time, bukan request–response.

@injectable
class WatchLiveAuctionEventsUseCase {
  final LiveAuctionRepository _repository;

  WatchLiveAuctionEventsUseCase(this._repository);

  Stream<LiveAuctionSocketEvent> call() => _repository.events;
}

@injectable
class WatchLiveAuctionConnectionUseCase {
  final LiveAuctionRepository _repository;

  WatchLiveAuctionConnectionUseCase(this._repository);

  Stream<SocketConnectionStatus> call() => _repository.connectionStatus;
}

@injectable
class JoinLiveAuctionUseCase {
  final LiveAuctionRepository _repository;

  JoinLiveAuctionUseCase(this._repository);

  Future<void> call(String auctionId) => _repository.connect(auctionId);
}

@injectable
class PlaceLiveBidUseCase {
  final LiveAuctionRepository _repository;

  PlaceLiveBidUseCase(this._repository);

  bool call({required String requestId, required int amount}) =>
      _repository.placeBid(requestId: requestId, amount: amount);
}

/// Minta snapshot ulang room (celah `seq`).
@injectable
class ResyncLiveAuctionUseCase {
  final LiveAuctionRepository _repository;

  ResyncLiveAuctionUseCase(this._repository);

  bool call() => _repository.requestSnapshot();
}

@injectable
class LeaveLiveAuctionUseCase {
  final LiveAuctionRepository _repository;

  LeaveLiveAuctionUseCase(this._repository);

  Future<void> call() => _repository.disconnect();
}
