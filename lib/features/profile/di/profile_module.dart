import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/profile/data/datasources/profile_remote_datasource.dart';

/// DI module fitur profil — mendaftarkan datasource Retrofit.
@module
abstract class ProfileModule {
  @lazySingleton
  ProfileRemoteDataSource profileRemoteDataSource(DioClient client) => ProfileRemoteDataSource(client.dio);
}
