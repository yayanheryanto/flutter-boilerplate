import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/npl_verification.dart';

abstract class AuctionRepository {
  /// `GET /auctions` (pencarian, urutan, filter & pagination di server).
  Future<Either<AppFailure, AuctionPage>> getAuctionList(AuctionListParams params);

  /// `GET /auctions/{auction_id}`.
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId);

  Future<Either<AppFailure, List<AuctionItem>>> getAuctionsByCategory(
    AuctionCategory category,
  );

  /// `POST /auctions/{auction_id}/npl/verify` — cek NPL user untuk lelang ini.
  Future<Either<AppFailure, NplVerification>> verifyNpl({required String auctionId, required String nplNumber});

  /// NPL terakhir yang lolos verifikasi untuk [auctionId] (selama app berjalan).
  String? verifiedNpl(String auctionId);
}
