import 'package:injectable/injectable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Satu halaman daftar lelang (`GET /auctions`); pencarian, urutan, filter &
/// pagination dikerjakan server.
@injectable
class GetAuctionListUseCase extends UseCase<AuctionPage, AuctionListParams> {
  final AuctionRepository _repository;
  GetAuctionListUseCase(this._repository);

  @override
  Future<Either<AppFailure, AuctionPage>> call(AuctionListParams params) => _repository.getAuctionList(params);
}
