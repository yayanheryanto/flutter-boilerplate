import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/payment/data/datasources/payment_remote_datasource.dart';

/// DI module fitur pembayaran — mendaftarkan datasource Retrofit.
@module
abstract class PaymentModule {
  @lazySingleton
  PaymentRemoteDataSource paymentRemoteDataSource(DioClient client) => PaymentRemoteDataSource(client.dio);
}
