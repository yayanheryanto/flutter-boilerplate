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

  ArticleRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, List<Article>>> getArticles({int? limit}) {
    return _guard(() async {
      final model = await _remote.getArticles(limit);
      return model.items.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<AppFailure, Article>> getArticleDetail(String id) {
    return _guard(() async {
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
