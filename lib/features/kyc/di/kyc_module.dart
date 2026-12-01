import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/kyc/data/datasources/kyc_remote_datasource.dart';

/// DI module fitur KYC — mendaftarkan datasource Retrofit.
@module
abstract class KycModule {
  @lazySingleton
  KycRemoteDataSource kycRemoteDataSource(DioClient client) => KycRemoteDataSource(client.dio);
}
