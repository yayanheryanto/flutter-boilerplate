import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/domain/repositories/npl_repository.dart';

/// Harga NPL & lokasi lelang untuk satu jenis produk; params = `product_id`
/// (`MM4` mobil, `MM2` motor).
@injectable
class GetNplProductUseCase extends UseCase<NplProduct, String> {
  final NplRepository _repository;
  GetNplProductUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplProduct>> call(String params) => _repository.getProduct(params);
}
