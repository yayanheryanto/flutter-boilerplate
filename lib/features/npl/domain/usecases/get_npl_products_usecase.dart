import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/domain/repositories/npl_repository.dart';

/// Jenis NPL yang bisa dibeli (Mobil `MM4`, Motor `MM2`) beserta harganya.
@injectable
class GetNplProductsUseCase extends UseCaseNoParams<List<NplProduct>> {
  final NplRepository _repository;
  GetNplProductsUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<NplProduct>>> call() => _repository.getProducts();
}
