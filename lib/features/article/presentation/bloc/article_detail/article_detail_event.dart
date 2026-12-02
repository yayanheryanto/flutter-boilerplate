part of 'article_detail_bloc.dart';

sealed class ArticleDetailEvent extends Equatable {
  const ArticleDetailEvent();

  @override
  List<Object?> get props => [];
}

final class ArticleDetailRequested extends ArticleDetailEvent {
  final String id;

  const ArticleDetailRequested(this.id);

  @override
  List<Object?> get props => [id];
}
