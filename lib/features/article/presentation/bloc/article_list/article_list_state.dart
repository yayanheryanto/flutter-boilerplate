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

  /// Halaman terakhir yang sudah dimuat.
  final int page;
  final bool hasMore;
  final bool isRefreshing;
  final bool isLoadingMore;

  /// Memuat halaman berikutnya gagal → tampilkan "Coba lagi" di bawah daftar.
  final bool loadMoreFailed;

  const ArticleListLoaded(
    this.articles, {
    this.page = 1,
    this.hasMore = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  ArticleListLoaded copyWith({bool? isRefreshing, bool? isLoadingMore, bool? loadMoreFailed}) => ArticleListLoaded(
        articles,
        page: page,
        hasMore: hasMore,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      );

  @override
  List<Object?> get props => [articles, page, hasMore, isRefreshing, isLoadingMore, loadMoreFailed];
}

final class ArticleListFailure extends ArticleListState {
  final String message;

  const ArticleListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
