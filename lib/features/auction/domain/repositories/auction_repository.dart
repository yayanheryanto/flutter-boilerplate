import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_session.dart';

abstract class AuctionRepository {
  /// `GET /auctions`; [productId] `MM4` mobil, `MM2` motor, `null` semua.
  Future<Either<AppFailure, List<AuctionListItem>>> getAuctionList({String? productId});

  /// `GET /auctions/{auction_id}`.
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId);

  /// `GET /auction-sessions?product_id=` — sesi berlangsung & akan datang.
  Future<Either<AppFailure, List<AuctionSession>>> getAuctionSessions({required String productId});

  Future<Either<AppFailure, List<AuctionItem>>> getAuctionsByCategory(
    AuctionCategory category,
  );
}
