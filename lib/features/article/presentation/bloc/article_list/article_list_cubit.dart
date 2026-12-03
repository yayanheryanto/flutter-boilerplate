import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/usecases/article_usecases.dart';

part 'article_list_state.dart';

/// Artikel terbaru untuk bagian "Artikel" di dashboard.
@injectable
class ArticleListCubit extends Cubit<ArticleListState> {
  final GetArticlesUseCase _getArticles;

  ArticleListCubit(this._getArticles) : super(const ArticleListLoading());

  /// Muat (atau muat ulang) daftar. [limit] = jumlah maksimal.
  Future<void> load({int? limit}) async {
    final current = state;
    // Saat pull-to-refresh, data lama tetap tampil (tanpa skeleton).
    if (current is ArticleListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const ArticleListLoading());
    }

    final result = await _getArticles(limit);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        current is ArticleListLoaded
            // Gagal refresh → tetap tampilkan data lama.
            ? current.copyWith(isRefreshing: false)
            : ArticleListFailure(failure.message),
      ),
      (items) => emit(ArticleListLoaded(items)),
    );
  }
}
