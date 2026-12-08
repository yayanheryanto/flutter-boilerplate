import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/repositories/article_repository.dart';

/// Artikel terbaru per halaman; params = `(page, perPage)`.
@injectable
class GetArticlesUseCase extends UseCase<ArticlePage, ({int page, int perPage})> {
  final ArticleRepository _repository;

  GetArticlesUseCase(this._repository);

  @override
  Future<Either<AppFailure, ArticlePage>> call(({int page, int perPage}) params) =>
      _repository.getArticles(page: params.page, perPage: params.perPage);
}

@injectable
class GetArticleDetailUseCase extends UseCase<Article, String> {
  final ArticleRepository _repository;

  GetArticleDetailUseCase(this._repository);

  /// [params] = id artikel.
  @override
  Future<Either<AppFailure, Article>> call(String params) => _repository.getArticleDetail(params);
}
