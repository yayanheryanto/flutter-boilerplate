import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/article/domain/entities/article.dart';

abstract class ArticleRepository {
  /// Artikel terbaru per halaman (isi lengkap bisa belum ada).
  Future<Either<AppFailure, ArticlePage>> getArticles({required int page, required int perPage});

  /// Artikel lengkap beserta isinya.
  Future<Either<AppFailure, Article>> getArticleDetail(String id);
}
