import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/data/datasources/auction_datasource.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';
import 'package:emas/core/utils/app_logger.dart';

@LazySingleton(as: AuctionRepository)
class AuctionRepositoryImpl implements AuctionRepository {
  final AuctionDataSource _dataSource;

  AuctionRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, List<AuctionListItem>>> getAuctionList() async {
    try {
      return Right(await _dataSource.getAuctionList());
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
