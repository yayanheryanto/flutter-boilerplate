import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:emas/features/auction/data/datasources/auction_datasource.dart';
import 'package:emas/features/auction/data/datasources/auction_remote_datasource.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_session.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';
import 'package:emas/core/utils/app_logger.dart';

@LazySingleton(as: AuctionRepository)
class AuctionRepositoryImpl implements AuctionRepository {
  final AuctionDataSource _dataSource;
  final AuctionRemoteDataSource _remote;

  AuctionRepositoryImpl(this._dataSource, this._remote);

  @override
  Future<Either<AppFailure, List<AuctionListItem>>> getAuctionList({String? productId}) => _guard(() async {
        final models = await _remote.getAuctions(productId);
        return models.map((m) => m.toEntity()).toList(growable: false);
      });

  @override
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId) =>
      _guard(() async => (await _remote.getAuctionDetail(auctionId)).toEntity());

  @override
  Future<Either<AppFailure, List<AuctionSession>>> getAuctionSessions({required String productId}) => _guard(() async {
        final models = await _remote.getAuctionSessions(productId);
        return models.map((m) => m.toEntity()).toList(growable: false);
      });

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'AuctionRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<AppFailure, List<AuctionItem>>> getAuctionsByCategory(
    AuctionCategory category,
  ) async {
    try {
      return Right(await _dataSource.getAuctionsByCategory(category));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'AuctionRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
