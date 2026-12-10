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
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/npl_verification.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';
import 'package:emas/core/utils/app_logger.dart';

@LazySingleton(as: AuctionRepository)
class AuctionRepositoryImpl implements AuctionRepository {
  final AuctionDataSource _dataSource;
  final AuctionRemoteDataSource _remote;

  AuctionRepositoryImpl(this._dataSource, this._remote);

  @override
  Future<Either<AppFailure, AuctionPage>> getAuctionList(AuctionListParams params) => _guard(() async {
        final query = params.query?.trim();
        final model = await _remote.getAuctions(
          params.productId,
          params.page,
          params.perPage,
          query: query == null || query.isEmpty ? null : query,
          sort: params.sort?.apiValue,
          minPrice: params.minPrice,
          maxPrice: params.maxPrice,
          status: params.status?.name,
        );
        return model.toEntity();
      });

  @override
  Future<Either<AppFailure, AuctionDetail>> getAuctionDetail(String auctionId) =>
      _guard(() async => (await _remote.getAuctionDetail(auctionId)).toEntity());

  /// NPL terverifikasi per lelang (memori; hilang saat app ditutup).
  final _verifiedNpl = <String, String>{};

  @override
  Future<Either<AppFailure, NplVerification>> verifyNpl({required String auctionId, required String nplNumber}) =>
      _guard(() async {
        final result = (await _remote.verifyNpl(auctionId, {'npl_number': nplNumber})).toEntity();
        _verifiedNpl[auctionId] = result.nplNumber;
        return result;
      });

  @override
  String? verifiedNpl(String auctionId) => _verifiedNpl[auctionId];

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
