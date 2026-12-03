part of 'article_detail_cubit.dart';

sealed class ArticleDetailState extends Equatable {
  const ArticleDetailState();

  @override
  List<Object?> get props => [];
}

final class ArticleDetailLoading extends ArticleDetailState {
  const ArticleDetailLoading();
}

final class ArticleDetailLoaded extends ArticleDetailState {
  final Article article;

  const ArticleDetailLoaded(this.article);

  @override
  List<Object?> get props => [article];
}

final class ArticleDetailFailure extends ArticleDetailState {
  final String message;

  const ArticleDetailFailure(this.message);

  @override
  List<Object?> get props => [message];
}
