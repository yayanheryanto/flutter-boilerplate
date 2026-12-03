import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/usecases/article_usecases.dart';

part 'article_detail_state.dart';

/// Detail satu artikel. Selalu mengambil dari API berdasarkan id agar halaman
/// juga bisa dibuka langsung lewat deep link `/article/:id`.
@injectable
class ArticleDetailCubit extends Cubit<ArticleDetailState> {
  final GetArticleDetailUseCase _getArticleDetail;

  ArticleDetailCubit(this._getArticleDetail) : super(const ArticleDetailLoading());

  Future<void> load(String id) async {
    emit(const ArticleDetailLoading());
    final result = await _getArticleDetail(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(ArticleDetailFailure(failure.message)),
      (item) => emit(ArticleDetailLoaded(item)),
    );
  }
}
