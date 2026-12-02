import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/usecases/article_usecases.dart';

part 'article_detail_event.dart';
part 'article_detail_state.dart';

/// Detail satu artikel. Selalu mengambil dari API berdasarkan id agar halaman
/// juga bisa dibuka langsung lewat deep link `/article/:id`.
@injectable
class ArticleDetailBloc extends Bloc<ArticleDetailEvent, ArticleDetailState> {
  final GetArticleDetailUseCase _getArticleDetail;

  ArticleDetailBloc(this._getArticleDetail) : super(const ArticleDetailLoading()) {
    on<ArticleDetailRequested>(_onRequested);
  }

  Future<void> _onRequested(ArticleDetailRequested event, Emitter<ArticleDetailState> emit) async {
    emit(const ArticleDetailLoading());

    final result = await _getArticleDetail(event.id);

    result.fold(
      (failure) => emit(ArticleDetailFailure(failure.message)),
      (article) => emit(ArticleDetailLoaded(article)),
    );
  }
}
