import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/payment/data/datasources/payment_endpoints.dart';
import 'package:emas/features/payment/data/models/payment_instruction_model.dart';
import 'package:emas/features/payment/data/models/payment_model.dart';

part 'payment_remote_datasource.g.dart';

@RestApi()
abstract class PaymentRemoteDataSource {
  factory PaymentRemoteDataSource(Dio dio, {String? baseUrl}) = _PaymentRemoteDataSource;

  @GET(PaymentEndpoints.detail)
  Future<PaymentModel> getPayment(@Path('payment_id') String paymentId);

  @GET(PaymentEndpoints.instructions)
  Future<PaymentInstructionListModel> getInstructions(@Path('method_id') String methodId);

  @POST(PaymentEndpoints.simulatePaid)
  Future<PaymentModel> simulatePaid(@Path('payment_id') String paymentId);
}
