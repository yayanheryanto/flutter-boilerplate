import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/repositories/article_repository.dart';

/// Artikel terbaru; [params] = jumlah maksimal (`null` = semua).
@injectable
class GetArticlesUseCase extends UseCase<List<Article>, int?> {
  final ArticleRepository _repository;

  GetArticlesUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<Article>>> call(int? params) => _repository.getArticles(limit: params);
}

@injectable
class GetArticleDetailUseCase extends UseCase<Article, String> {
  final ArticleRepository _repository;

  GetArticleDetailUseCase(this._repository);

  /// [params] = id artikel.
  @override
  Future<Either<AppFailure, Article>> call(String params) => _repository.getArticleDetail(params);
}
