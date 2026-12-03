part of 'article_list_cubit.dart';

sealed class ArticleListState extends Equatable {
  const ArticleListState();

  @override
  List<Object?> get props => [];
}

final class ArticleListLoading extends ArticleListState {
  const ArticleListLoading();
}

final class ArticleListLoaded extends ArticleListState {
  final List<Article> articles;
  final bool isRefreshing;

  const ArticleListLoaded(this.articles, {this.isRefreshing = false});

  ArticleListLoaded copyWith({bool? isRefreshing}) =>
      ArticleListLoaded(articles, isRefreshing: isRefreshing ?? this.isRefreshing);

  @override
  List<Object?> get props => [articles, isRefreshing];
}

final class ArticleListFailure extends ArticleListState {
  final String message;

  const ArticleListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
