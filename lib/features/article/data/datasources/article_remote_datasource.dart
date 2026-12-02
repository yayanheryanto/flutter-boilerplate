import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/article/data/datasources/article_endpoints.dart';
import 'package:emas/features/article/data/models/article_model.dart';

part 'article_remote_datasource.g.dart';

/// Kontrak HTTP artikel. Selama `AppConfig.useMock` aktif, dijawab oleh
/// `article_mock_api.dart` lewat `MockInterceptor`.
@RestApi()
abstract class ArticleRemoteDataSource {
  factory ArticleRemoteDataSource(Dio dio, {String baseUrl}) = _ArticleRemoteDataSource;

  /// Artikel terbaru; [limit] = jumlah maksimal item.
  @GET(ArticleEndpoints.list)
  Future<ArticleListModel> getArticles(@Query('limit') int? limit);

  @GET(ArticleEndpoints.detail)
  Future<ArticleModel> getArticleDetail(@Path('id') String id);
}
