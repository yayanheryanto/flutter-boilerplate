import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/article/data/datasources/article_remote_datasource.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/domain/repositories/article_repository.dart';

@LazySingleton(as: ArticleRepository)
class ArticleRepositoryImpl implements ArticleRepository {
  final ArticleRemoteDataSource _remote;

  /// Artikel dari daftar yang sudah berisi `content`, per id. Dipakai halaman
  /// detail agar tidak perlu request lagi.
  final Map<String, Article> _fullArticles = {};

  ArticleRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, ArticlePage>> getArticles({required int page, required int perPage}) {
    return _guard(() async {
      final models = await _remote.getArticles(page, perPage);
      final items = models.map((e) => e.toEntity()).toList(growable: false);
      for (final article in items) {
        if (article.content.trim().isNotEmpty) _fullArticles[article.id] = article;
      }
      // Backend mengirim semua artikel sekaligus tanpa info pagination.
      return ArticlePage(items: items, page: page, perPage: perPage, total: items.length, hasMore: false);
    });
  }

  @override
  Future<Either<AppFailure, Article>> getArticleDetail(String id) {
    return _guard(() async {
      final cached = _fullArticles[id];
      if (cached != null) return cached;
      final model = await _remote.getArticleDetail(id);
      return model.toEntity();
    });
  }

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      // Detail teknis hanya ke log; user melihat pesan umum.
      AppLogger.e('Unexpected error', tag: 'ArticleRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
