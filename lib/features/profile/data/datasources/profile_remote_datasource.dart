import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/profile/data/datasources/profile_endpoints.dart';
import 'package:emas/features/profile/data/models/profile_model.dart';

part 'profile_remote_datasource.g.dart';

/// Kontrak HTTP profil. Selama `AppConfig.useMock` aktif, dijawab oleh
/// `profile_mock_api.dart` lewat `MockInterceptor`.
@RestApi()
abstract class ProfileRemoteDataSource {
  factory ProfileRemoteDataSource(Dio dio, {String baseUrl}) = _ProfileRemoteDataSource;

  @GET(ProfileEndpoints.profile)
  Future<ProfileModel> getProfile();
}
