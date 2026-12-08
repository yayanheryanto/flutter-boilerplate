import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/usecases/article_usecases.dart';

part 'article_list_state.dart';

/// Daftar artikel terbaru (`GET /articles?page=&per_page=`):
/// - dashboard: halaman 1 saja, `perPage` = [dashboardPerPage]
/// - halaman semua artikel: [pagePerPage] per halaman + [loadMore] saat scroll
@injectable
class ArticleListCubit extends Cubit<ArticleListState> {
  /// Jumlah artikel di bagian "Artikel" dashboard.
  static const int dashboardPerPage = 5;

  /// Jumlah artikel per halaman di halaman semua artikel.
  static const int pagePerPage = 10;

  final GetArticlesUseCase _getArticles;
  int _perPage = pagePerPage;

  ArticleListCubit(this._getArticles) : super(const ArticleListLoading());

  /// Muat (atau muat ulang) dari halaman 1.
  Future<void> load({int perPage = pagePerPage}) async {
    _perPage = perPage;
    final current = state;
    // Saat pull-to-refresh, data lama tetap tampil (tanpa skeleton).
    if (current is ArticleListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const ArticleListLoading());
    }

    final result = await _getArticles((page: 1, perPage: perPage));
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        current is ArticleListLoaded
            // Gagal refresh → tetap tampilkan data lama.
            ? current.copyWith(isRefreshing: false)
            : ArticleListFailure(failure.message),
      ),
      (page) => emit(ArticleListLoaded(page.items, page: page.page, hasMore: page.hasMore)),
    );
  }

  /// Halaman berikutnya (dipanggil saat scroll mendekati bawah).
  Future<void> loadMore() async {
    final current = state;
    if (current is! ArticleListLoaded || !current.hasMore || current.isLoadingMore || current.isRefreshing) return;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));

    final result = await _getArticles((page: current.page + 1, perPage: _perPage));
    if (isClosed) return;
    final latest = state;
    // Di-refresh selama memuat → hasil halaman lama dibuang.
    if (latest is! ArticleListLoaded || latest.page != current.page) return;

    result.fold(
      (_) => emit(latest.copyWith(isLoadingMore: false, loadMoreFailed: true)),
      (page) => emit(
        ArticleListLoaded(
          // Hindari duplikat bila ada artikel baru di antara dua permintaan.
          [...latest.articles, ...page.items.where((a) => latest.articles.every((b) => b.id != a.id))],
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
    );
  }
}
