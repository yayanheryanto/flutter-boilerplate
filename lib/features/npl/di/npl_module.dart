import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/npl/data/datasources/npl_remote_datasource.dart';

/// DI module fitur NPL — mendaftarkan datasource Retrofit.
@module
abstract class NplModule {
  @lazySingleton
  NplRemoteDataSource nplRemoteDataSource(DioClient client) => NplRemoteDataSource(client.dio);
}
