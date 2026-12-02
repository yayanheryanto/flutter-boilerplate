import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/article/domain/entities/article.dart';

abstract class ArticleRepository {
  /// Artikel terbaru (tanpa isi lengkap); [limit] = jumlah maksimal.
  Future<Either<AppFailure, List<Article>>> getArticles({int? limit});

  /// Artikel lengkap beserta isinya.
  Future<Either<AppFailure, Article>> getArticleDetail(String id);
}
