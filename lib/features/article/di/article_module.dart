import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/article/data/datasources/article_remote_datasource.dart';

/// DI module fitur artikel — mendaftarkan datasource Retrofit.
@module
abstract class ArticleModule {
  @lazySingleton
  ArticleRemoteDataSource articleRemoteDataSource(DioClient client) => ArticleRemoteDataSource(client.dio);
}
