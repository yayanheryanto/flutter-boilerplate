import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';
import 'package:emas/features/npl/data/models/npl_order_model.dart';
import 'package:emas/features/npl/data/models/npl_product_model.dart';

part 'npl_remote_datasource.g.dart';

@RestApi()
abstract class NplRemoteDataSource {
  factory NplRemoteDataSource(Dio dio, {String? baseUrl}) = _NplRemoteDataSource;

  @GET(NplEndpoints.product)
  Future<NplProductModel> getProduct(@Path('product_id') String productId);

  @GET(NplEndpoints.paymentMethods)
  Future<PaymentMethodListModel> getPaymentMethods();

  /// Body: `{ "items": [{product_id, branch_code, schedule_id, quantity}], "payment_method_id" }`.
  @POST(NplEndpoints.orders)
  Future<NplOrderModel> createOrder(@Body() Map<String, dynamic> body);

  @GET(NplEndpoints.orders)
  Future<NplOrderListModel> getOrders(
    @Query('status') String status,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  @GET(NplEndpoints.numbers)
  Future<PurchasedNplListModel> getNpls(
    @Query('status') String status,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  @GET(NplEndpoints.orderDetail)
  Future<NplOrderModel> getOrder(@Path('order_id') String orderId);
}
