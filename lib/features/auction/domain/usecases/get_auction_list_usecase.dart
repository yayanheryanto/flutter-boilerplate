import 'package:injectable/injectable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Daftar lelang; params = `product_id` (`MM4` mobil, `MM2` motor, `all` / `null` semua).
///
/// Pencarian, urutan & filter masih di aplikasi, jadi memuat satu halaman besar
/// ([perPage]). TODO(api): infinite scroll setelah urutan & filter pindah ke backend.
@injectable
class GetAuctionListUseCase extends UseCase<List<AuctionListItem>, String?> {
  /// Batas maksimum `per_page` backend.
  static const int perPage = 50;

  final AuctionRepository _repository;
  GetAuctionListUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<AuctionListItem>>> call(String? params) =>
      _repository.getAuctionList(productId: params, perPage: perPage);
}
