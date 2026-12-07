import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/auction/data/datasources/auction_remote_datasource.dart';

/// DI module fitur lelang — mendaftarkan datasource Retrofit.
@module
abstract class AuctionModule {
  @lazySingleton
  AuctionRemoteDataSource auctionRemoteDataSource(DioClient client) => AuctionRemoteDataSource(client.dio);
}
