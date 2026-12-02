part of 'article_list_bloc.dart';

sealed class ArticleListEvent extends Equatable {
  const ArticleListEvent();

  @override
  List<Object?> get props => [];
}

/// Muat (atau muat ulang) artikel terbaru.
final class ArticleListRequested extends ArticleListEvent {
  /// Jumlah maksimal artikel; `null` = semua.
  final int? limit;

  const ArticleListRequested({this.limit});

  @override
  List<Object?> get props => [limit];
}
