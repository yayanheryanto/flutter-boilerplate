import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';
import 'package:emas/features/auction/data/models/auction_detail_model.dart';
import 'package:emas/features/auction/data/models/auction_list_item_model.dart';
import 'package:emas/features/auction/data/models/npl_verification_model.dart';

part 'auction_remote_datasource.g.dart';

@RestApi()
abstract class AuctionRemoteDataSource {
  factory AuctionRemoteDataSource(Dio dio, {String? baseUrl}) = _AuctionRemoteDataSource;

  /// [productId] menyaring jenis produk (`MM4` mobil, `MM2` motor, `all` / `null`
  /// = semua); [page] mulai 1, [perPage] item per halaman; [query] cari nama /
  /// lokasi; [sort] `newest` / `lowest_price` / `highest_price`.
  @GET(AuctionEndpoints.auctions)
  Future<AuctionListModel> getAuctions(
    @Query('product_id') String? productId,
    @Query('page') int page,
    @Query('per_page') int perPage, {
    @Query('q') String? query,
    @Query('sort') String? sort,
    @Query('min_price') int? minPrice,
    @Query('max_price') int? maxPrice,
    @Query('status') String? status,
  });

  @GET(AuctionEndpoints.auctionDetail)
  Future<AuctionDetailModel> getAuctionDetail(@Path('auction_id') String auctionId);

  /// Body: `{ "npl_number": "12345678" }`.
  @POST(AuctionEndpoints.nplVerify)
  Future<NplVerificationModel> verifyNpl(
    @Path('auction_id') String auctionId,
    @Body() Map<String, dynamic> body,
  );
}
