import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/auction_session.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Jadwal sesi lelang (Ikut Lelang); params = `product_id` (`MM4` mobil, `MM2` motor).
@injectable
class GetAuctionSessionsUseCase extends UseCase<List<AuctionSession>, String> {
  final AuctionRepository _repository;
  GetAuctionSessionsUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<AuctionSession>>> call(String params) =>
      _repository.getAuctionSessions(productId: params);
}
