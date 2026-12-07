import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Detail lelang; params = `auction_id`.
@injectable
class GetAuctionDetailUseCase extends UseCase<AuctionDetail, String> {
  final AuctionRepository _repository;
  GetAuctionDetailUseCase(this._repository);

  @override
  Future<Either<AppFailure, AuctionDetail>> call(String params) => _repository.getAuctionDetail(params);
}
