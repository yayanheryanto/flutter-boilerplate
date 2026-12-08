import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';

abstract class AuctionRepository {
  /// `GET /auctions`; [productId] `MM4` mobil, `MM2` motor, `all` / `null` semua;
  /// [limit] jumlah maksimum item.
  Future<Either<AppFailure, List<AuctionListItem>>> getAuctionList({String? productId, int? limit});

  /// `GET /auctions/{auction_id}`.
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId);

  Future<Either<AppFailure, List<AuctionItem>>> getAuctionsByCategory(
    AuctionCategory category,
  );
}
