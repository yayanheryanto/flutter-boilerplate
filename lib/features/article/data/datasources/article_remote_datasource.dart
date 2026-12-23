import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/article/data/datasources/article_endpoints.dart';
import 'package:emas/features/article/data/models/article_model.dart';

part 'article_remote_datasource.g.dart';

/// Kontrak HTTP artikel — langsung ke backend asli, tanpa mock.
@RestApi()
abstract class ArticleRemoteDataSource {
  factory ArticleRemoteDataSource(Dio dio, {String baseUrl}) = _ArticleRemoteDataSource;

  /// Artikel terbaru; `response` langsung berupa array. [page] & [perPage]
  /// tetap dikirim, tapi backend belum membagi halaman (semua dikirim).
  @GET(ArticleEndpoints.list)
  Future<List<ArticleModel>> getArticles(@Query('page') int page, @Query('per_page') int perPage);

  @GET(ArticleEndpoints.detail)
  Future<ArticleModel> getArticleDetail(@Path('id') String id);
}
