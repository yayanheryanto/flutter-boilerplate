import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Jadwal Lelang di dashboard: lelang terdekat dari semua kategori
/// (`GET /auctions?product_id=all&page=1&per_page=`); params = jumlah item.
@injectable
class GetAuctionScheduleUseCase extends UseCase<List<AuctionListItem>, int> {
  /// `product_id` untuk semua kategori.
  static const allProducts = 'all';

  final AuctionRepository _repository;
  GetAuctionScheduleUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<AuctionListItem>>> call(int params) async =>
      (await _repository.getAuctionList(AuctionListParams(productId: allProducts, perPage: params)))
          .map((page) => page.items);
}
