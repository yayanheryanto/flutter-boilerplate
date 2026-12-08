import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';

abstract class AuctionRepository {
  /// `GET /auctions?page=&per_page=`; [productId] `MM4` mobil, `MM2` motor,
  /// `all` / `null` semua.
  Future<Either<AppFailure, List<AuctionListItem>>> getAuctionList({
    String? productId,
    int page = 1,
    required int perPage,
  });

  /// `GET /auctions/{auction_id}`.
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId);

  Future<Either<AppFailure, List<AuctionItem>>> getAuctionsByCategory(
    AuctionCategory category,
  );
}
