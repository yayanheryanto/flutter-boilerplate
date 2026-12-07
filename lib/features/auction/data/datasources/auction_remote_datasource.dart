import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';
import 'package:emas/features/auction/data/models/auction_detail_model.dart';
import 'package:emas/features/auction/data/models/auction_list_item_model.dart';
import 'package:emas/features/auction/data/models/auction_session_model.dart';

part 'auction_remote_datasource.g.dart';

@RestApi()
abstract class AuctionRemoteDataSource {
  factory AuctionRemoteDataSource(Dio dio, {String? baseUrl}) = _AuctionRemoteDataSource;

  /// [productId] menyaring jenis produk (`MM4` mobil, `MM2` motor); `null` = semua.
  @GET(AuctionEndpoints.auctions)
  Future<List<AuctionListItemModel>> getAuctions(@Query('product_id') String? productId);

  @GET(AuctionEndpoints.auctionDetail)
  Future<AuctionDetailModel> getAuctionDetail(@Path('auction_id') String auctionId);

  /// Sesi lelang yang sedang berlangsung & akan datang untuk [productId].
  @GET(AuctionEndpoints.auctionSessions)
  Future<List<AuctionSessionModel>> getAuctionSessions(@Query('product_id') String productId);
}
