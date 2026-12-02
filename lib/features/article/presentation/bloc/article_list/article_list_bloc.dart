import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/usecases/article_usecases.dart';

part 'article_list_event.dart';
part 'article_list_state.dart';

/// Artikel terbaru untuk bagian "Artikel" di dashboard.
@injectable
class ArticleListBloc extends Bloc<ArticleListEvent, ArticleListState> {
  final GetArticlesUseCase _getArticles;

  ArticleListBloc(this._getArticles) : super(const ArticleListLoading()) {
    on<ArticleListRequested>(_onRequested);
  }

  Future<void> _onRequested(ArticleListRequested event, Emitter<ArticleListState> emit) async {
    final current = state;
    // Saat pull-to-refresh, artikel lama tetap tampil (tanpa skeleton).
    if (current is ArticleListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const ArticleListLoading());
    }

    final result = await _getArticles(event.limit);

    result.fold(
      (failure) => emit(
        current is ArticleListLoaded
            // Gagal refresh → tetap tampilkan data lama.
            ? current.copyWith(isRefreshing: false)
            : ArticleListFailure(failure.message),
      ),
      (articles) => emit(ArticleListLoaded(articles)),
    );
  }
}
