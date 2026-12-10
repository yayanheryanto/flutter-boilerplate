import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';
import 'package:emas/features/npl/data/models/npl_product_model.dart';

part 'npl_remote_datasource.g.dart';

@RestApi()
abstract class NplRemoteDataSource {
  factory NplRemoteDataSource(Dio dio, {String? baseUrl}) = _NplRemoteDataSource;

  @GET(NplEndpoints.product)
  Future<NplProductModel> getProduct(@Path('product_id') String productId);
}
